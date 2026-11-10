# This prepares capacity, never launches dynamic instances or starts a scaler.
resource "aws_iam_role" "autoscaler" {
  provider = aws.account2
  count    = var.enable_autoscaler ? 1 : 0
  name     = "${var.name}-autoscaler-controller"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Principal = { Service = "ec2.amazonaws.com" } }]
  })
}
resource "aws_iam_instance_profile" "autoscaler" {
  provider = aws.account2
  count    = var.enable_autoscaler ? 1 : 0
  name     = "${var.name}-autoscaler-controller"
  role     = aws_iam_role.autoscaler[0].name
}

module "autoscaler3" {
  source              = "../../modules/autoscaler-worker"
  providers           = { aws = aws.account3 }
  count               = var.enable_autoscaler ? 1 : 0
  project             = var.name
  account_key         = "account-3"
  account_id          = var.accounts["account-3"].id
  region              = var.region
  controller_role_arn = aws_iam_role.autoscaler[0].arn
  ami_id              = var.ami_id
  subnet_id           = module.account3.subnet_ids.private_primary
  security_group_id   = module.account3.groups.worker
  public_key          = var.autoscaler_ssh_public_key
  ssh_port            = var.ports.ssh
  root_gib            = var.root_volume_gib.worker
}
module "autoscaler4" {
  source              = "../../modules/autoscaler-worker"
  providers           = { aws = aws.account4 }
  count               = var.enable_autoscaler ? 1 : 0
  project             = var.name
  account_key         = "account-4"
  account_id          = var.accounts["account-4"].id
  region              = var.region
  controller_role_arn = aws_iam_role.autoscaler[0].arn
  ami_id              = var.ami_id
  subnet_id           = module.account4.subnet_ids.private_primary
  security_group_id   = module.account4.groups.worker
  public_key          = var.autoscaler_ssh_public_key
  ssh_port            = var.ports.ssh
  root_gib            = var.root_volume_gib.worker
}
module "autoscaler5" {
  source              = "../../modules/autoscaler-worker"
  providers           = { aws = aws.account5 }
  count               = var.enable_autoscaler ? 1 : 0
  project             = var.name
  account_key         = "account-5"
  account_id          = var.accounts["account-5"].id
  region              = var.region
  controller_role_arn = aws_iam_role.autoscaler[0].arn
  ami_id              = var.ami_id
  subnet_id           = module.account5.subnet_ids.private_primary
  security_group_id   = module.account5.groups.worker
  public_key          = var.autoscaler_ssh_public_key
  ssh_port            = var.ports.ssh
  root_gib            = var.root_volume_gib.worker
}

locals {
  autoscaler_accounts = var.enable_autoscaler ? {
    account-3 = module.autoscaler3[0].config
    account-4 = module.autoscaler4[0].config
    account-5 = module.autoscaler5[0].config
  } : {}
}
resource "aws_iam_role_policy" "autoscaler" {
  provider = aws.account2
  count    = var.enable_autoscaler ? 1 : 0
  name     = "assume-worker-accounts"
  role     = aws_iam_role.autoscaler[0].id
  policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Resource = [for account in values(local.autoscaler_accounts) : account.role_arn] }]
  })
}

# Keep the bastion as the only SSH entry point to workers, including Ansible
# running on the controller. No direct controller -> worker SSH rule is added.
resource "aws_vpc_security_group_ingress_rule" "autoscaler_bastion" {
  provider          = aws.account1
  count             = var.enable_autoscaler ? 1 : 0
  security_group_id = module.account1.groups.bastion
  cidr_ipv4         = local.control_cidr
  ip_protocol       = "tcp"
  from_port         = var.ports.ssh
  to_port           = var.ports.ssh
  description       = "Autoscaler controller SSH via bastion"
}
resource "aws_vpc_security_group_egress_rule" "autoscaler_bastion" {
  provider          = aws.account2
  count             = var.enable_autoscaler ? 1 : 0
  security_group_id = module.account2.groups.control
  cidr_ipv4         = local.bastion_cidr
  ip_protocol       = "tcp"
  from_port         = var.ports.ssh
  to_port           = var.ports.ssh
  description       = "Autoscaler SSH to bastion only"
}

output "autoscaler" {
  description = "Preparation contract only. Limits and approvals must be enforced by the future scaler before RunInstances."
  value = {
    enabled                = var.enable_autoscaler, region = var.region,
    controller_instance_id = local.instances.control.id,
    bastion_private_ip     = local.instances.bastion.private_ip, ssh_port = var.ports.ssh,
    fixed_worker_ids       = [for account in sort(tolist(local.worker_accounts)) : values(local.account_modules[account].instances)[0].id],
    max_extra_workers      = 3, accounts = local.autoscaler_accounts
  }
}
