locals {
  # Keep explicit provider-bound module calls; share only their output projections.
  account_modules = {
    account-1 = module.account1
    account-2 = module.account2
    account-3 = module.account3
    account-4 = module.account4
    account-5 = module.account5
  }
  account_links = { for key, account in local.account_modules : key => {
    account_id      = var.accounts[key].id
    region          = var.region
    vpc_id          = account.vpc_id
    vpc_cidr        = var.accounts[key].vpc_cidr
    route_table_ids = account.route_table_ids
    subnet_ids      = account.subnet_ids
    subnet_cidrs    = account.subnet_cidrs
  } }
  groups                  = { for key, account in local.account_modules : key => account.groups }
  instances               = merge([for account in values(local.account_modules) : account.instances]...)
  k8s_accounts            = toset(["account-2", "account-3", "account-4", "account-5"])
  worker_accounts         = toset(["account-3", "account-4", "account-5"])
  bastion_cidr            = "${local.instances.bastion.private_ip}/32"
  control_cidr            = "${local.instances.control.private_ip}/32"
  kafka_bootstrap_servers = join(",", [for broker in sort(keys(var.kafka_proxy_ports)) : "${local.instances.bastion.private_ip}:${var.kafka_proxy_ports[broker]}"])
}
output "inventory" {
  description = "Non-secret connection metadata for subsequent Ansible; no service deployment is performed by Terraform."
  value = {
    nodes                    = local.instances
    ports                    = var.ports
    bastion_public_ip        = local.instances.bastion.public_ip
    nginx_public_ip          = local.instances.nginx.public_ip
    api_endpoint             = "${local.instances.control.private_ip}:${var.ports.api}"
    kubernetes_requirements  = { swap_enabled = false, kubelet_fail_swap_on = true, cni = "calico-vxlan", vxlan_port = var.ports.vxlan }
    kafka_wireguard_endpoint = { public_ip = local.instances.bastion.public_ip, port = var.ports.wireguard, tunnel_ip = "10.200.1.1" }
    kafka_proxy = {
      private_ip        = local.instances.bastion.private_ip
      ports             = var.kafka_proxy_ports
      backend_port      = 9094
      allowed_cidrs     = [for key in sort(tolist(local.worker_accounts)) : local.account_links[key].subnet_cidrs.private_primary]
      bootstrap_servers = local.kafka_bootstrap_servers
    }
    nginx_requirements = {
      service_allowed_cidrs          = sort(tolist(var.web_client_cidrs))
      public_oidc_documents_only     = true
      restrict_services_before_proxy = true
    }
  }
}
output "account_links" { value = local.account_links }
output "s3" {
  value = { bucket = module.data_lake.bucket_name, policy_arns = module.data_lake.policy_arns, access_paths = module.data_lake.access_paths }
}
output "postgresql_network" {
  description = "Inputs for the optional PostgreSQL stack in account-2; that stack owns no VPC or NAT."
  value = {
    vpc_id       = module.account2.vpc_id
    subnet_id    = module.account2.subnet_ids.private_primary
    az_id        = var.az_id
    bastion_cidr = local.bastion_cidr
  }
}
output "future_worker_inputs" {
  description = "Worker bootstrap inputs; optional launch templates and role ARNs are in the autoscaler output. No ASG or scaler process is created."
  value = { for key in local.worker_accounts : key => {
    account_id              = var.accounts[key].id
    subnet_id               = local.account_links[key].subnet_ids.private_primary
    subnet_cidr             = local.account_links[key].subnet_cidrs.private_primary
    security_group_id       = local.groups[key].worker
    ami_id                  = var.ami_id
    instance_type           = "t3.medium"
    root_gib                = var.root_volume_gib.worker
    key_name                = var.enable_autoscaler ? local.autoscaler_accounts[key].key_name : "${var.name}-${key}"
    ssh_port                = var.ports.ssh
    cpu_credits             = var.cpu_credits
    swap_enabled            = false
    kubelet_fail_swap_on    = true
    api_endpoint            = "${local.instances.control.private_ip}:${var.ports.api}"
    wireguard_required      = false
    kafka_bootstrap_servers = local.kafka_bootstrap_servers
    tags                    = { Project = var.name, Account = key, Role = "worker", Capacity = "dynamic", ManagedBy = "autoscaler" }
  } }
}
