locals {
  k8s_groups = { for key in local.k8s_accounts : key => local.groups[key][key == "account-2" ? "control" : "worker"] }
  # These peer rules are identical in both directions for all Kubernetes nodes.
  k8s_peer_rules = { for account, group in local.k8s_groups : account => merge(
    { for key in local.k8s_accounts : "vxlan-${key}" => { group_id = group, cidr = local.account_links[key].subnet_cidrs.private_primary, port = var.ports.vxlan, protocol = "udp" } },
    { for key in local.k8s_accounts : "kubelet-${key}" => { group_id = group, cidr = local.account_links[key].subnet_cidrs.private_primary, port = var.ports.kubelet } }
  ) }
  web_egress = { for account, groups in local.groups : account => merge(
    { for role, group in groups : "https-${role}" => { group_id = group, cidr = "0.0.0.0/0", port = 443 } },
    { for role, group in groups : "http-${role}" => { group_id = group, cidr = "0.0.0.0/0", port = 80 } }
  ) }
  ingress = merge(
    {
      account-1 = merge(
        { for cidr in var.admin_cidrs : "admin-${cidr}" => { group_id = local.groups["account-1"].bastion, cidr = cidr, port = var.ports.ssh } },
        { for cidr in var.home_public_cidrs : "home-nginx-${cidr}" => { group_id = local.groups["account-1"].nginx, cidr = cidr, port = var.ports.wireguard, protocol = "udp" } },
        { for cidr in var.home_public_cidrs : "home-bastion-${cidr}" => { group_id = local.groups["account-1"].bastion, cidr = cidr, port = var.ports.wireguard, protocol = "udp" } },
        { for key in local.worker_accounts : "worker-wg-${key}" => { group_id = local.groups["account-1"].bastion, cidr = local.account_links[key].subnet_cidrs.private_primary, port = var.ports.wireguard, protocol = "udp" } },
        { for cidr in var.web_client_cidrs : "web-http-${cidr}" => { group_id = local.groups["account-1"].nginx, cidr = cidr, port = 80 } },
        {
          # IAM must reach OIDC documents. Nginx must restrict all service paths before proxying.
          web-https     = { group_id = local.groups["account-1"].nginx, cidr = "0.0.0.0/0", port = 443 }
          nginx-ssh     = { group_id = local.groups["account-1"].nginx, cidr = local.bastion_cidr, port = var.ports.ssh }
          nginx-metrics = { group_id = local.groups["account-1"].nginx, cidr = local.bastion_cidr, port = var.ports.node_exporter }
        }
      )
    },
    { for account, group in local.k8s_groups : account => merge(
      {
        ssh     = { group_id = group, cidr = local.bastion_cidr, port = var.ports.ssh }
        metrics = { group_id = group, cidr = local.bastion_cidr, port = var.ports.node_exporter }
      },
      local.k8s_peer_rules[account],
      account == "account-2" ? merge(
        { for key in local.worker_accounts : "api-${key}" => { group_id = group, cidr = local.account_links[key].subnet_cidrs.private_primary, port = var.ports.api } },
        { api-admin = { group_id = group, cidr = local.bastion_cidr, port = var.ports.api } }
      ) : {}
    ) }
  )
  egress = merge(
    {
      account-1 = merge(
        local.web_egress["account-1"],
        { for cidr in var.home_public_cidrs : "home-nginx-${cidr}" => { group_id = local.groups["account-1"].nginx, cidr = cidr, port = 1, to_port = 65535, protocol = "udp" } },
        { for cidr in var.home_public_cidrs : "home-bastion-${cidr}" => { group_id = local.groups["account-1"].bastion, cidr = cidr, port = 1, to_port = 65535, protocol = "udp" } },
        { for key in local.k8s_accounts : "ssh-${key}" => { group_id = local.groups["account-1"].bastion, cidr = local.account_links[key].subnet_cidrs.private_primary, port = var.ports.ssh } },
        { for key in local.k8s_accounts : "metrics-${key}" => { group_id = local.groups["account-1"].bastion, cidr = local.account_links[key].subnet_cidrs.private_primary, port = var.ports.node_exporter } },
        { for key in local.worker_accounts : "wg-${key}" => { group_id = local.groups["account-1"].bastion, cidr = local.account_links[key].subnet_cidrs.private_primary, port = var.ports.wireguard, protocol = "udp" } },
        {
          nginx-ssh     = { group_id = local.groups["account-1"].bastion, cidr = "${local.instances.nginx.private_ip}/32", port = var.ports.ssh }
          nginx-metrics = { group_id = local.groups["account-1"].bastion, cidr = "${local.instances.nginx.private_ip}/32", port = var.ports.node_exporter }
          api           = { group_id = local.groups["account-1"].bastion, cidr = local.control_cidr, port = var.ports.api }
        }
      )
    },
    { for account, group in local.k8s_groups : account => merge(
      local.web_egress[account],
      local.k8s_peer_rules[account],
      { api = { group_id = group, cidr = local.control_cidr, port = var.ports.api } },
      account == "account-2" ? {} : {
        wireguard = { group_id = group, cidr = local.bastion_cidr, port = var.ports.wireguard, protocol = "udp" }
      }
    ) }
  )
}

module "rules1" {
  source         = "../../modules/security-rules"
  providers      = { aws = aws.account1 }
  public_ingress = local.ingress["account-1"]
  public_egress  = local.egress["account-1"]

}

module "rules2" {
  source         = "../../modules/security-rules"
  providers      = { aws = aws.account2 }
  public_ingress = local.ingress["account-2"]
  public_egress  = local.egress["account-2"]
  prefix_egress  = { s3 = { group_id = local.groups["account-2"].control, prefix_list_id = module.account2.s3_prefix_list_id, port = 443 } }
}

module "rules3" {
  source         = "../../modules/security-rules"
  providers      = { aws = aws.account3 }
  public_ingress = local.ingress["account-3"]
  public_egress  = local.egress["account-3"]
  prefix_egress  = { s3 = { group_id = local.groups["account-3"].worker, prefix_list_id = module.account3.s3_prefix_list_id, port = 443 } }
}

module "rules4" {
  source         = "../../modules/security-rules"
  providers      = { aws = aws.account4 }
  public_ingress = local.ingress["account-4"]
  public_egress  = local.egress["account-4"]
  prefix_egress  = { s3 = { group_id = local.groups["account-4"].worker, prefix_list_id = module.account4.s3_prefix_list_id, port = 443 } }
}

module "rules5" {
  source         = "../../modules/security-rules"
  providers      = { aws = aws.account5 }
  public_ingress = local.ingress["account-5"]
  public_egress  = local.egress["account-5"]
  prefix_egress  = { s3 = { group_id = local.groups["account-5"].worker, prefix_list_id = module.account5.s3_prefix_list_id, port = 443 } }
}
