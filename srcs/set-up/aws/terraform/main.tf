terraform {
  required_version = ">= 1.11, < 2.0"
  backend "s3" {}
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}
provider "aws" {
  alias               = "account1"
  region              = var.region
  profile             = var.accounts.account1.profile
  allowed_account_ids = [var.accounts.account1.id]
  default_tags { tags = { Project = var.name, Stack = "standalone-postgresql", ManagedBy = "terraform" } }
}
provider "aws" {
  alias               = "account2"
  region              = var.region
  profile             = var.accounts.account2.profile
  allowed_account_ids = [var.accounts.account2.id]
  default_tags { tags = { Project = var.name, Stack = "standalone-postgresql", ManagedBy = "terraform" } }
}
# Read only: this stack never owns the platform VPC, routes, NAT or bastion.
data "terraform_remote_state" "platform" {
  backend = "s3"
  config = {
    bucket  = var.platform_state.bucket
    key     = var.platform_state.key
    region  = var.region
    profile = var.accounts.account1.profile
  }
}
locals {
  platform   = data.terraform_remote_state.platform.outputs
  bastion    = local.platform.inventory.nodes.bastion
  nodes      = merge(module.account1.instances, module.account2.instances)
  peer_cidrs = [for name in sort(keys(local.nodes)) : "${local.nodes[name].private_ip}/32"]
  peer_ports = { postgres = 5437, patroni = 8013, etcd_client = 2384, etcd_peer = 2385 }
}
data "aws_instance" "bastion" {
  provider    = aws.account1
  instance_id = local.bastion.id
}
module "account1" {
  source         = "./modules/db-account"
  providers      = { aws = aws.account1 }
  name           = "${var.name}1"
  account        = "account-1"
  node_names     = ["postgresql-1", "postgresql-2"]
  vpc_id         = local.platform.account_links["account-1"].vpc_id
  route_table_id = local.platform.account_links["account-1"].route_table_ids.private_primary
  subnet_cidr    = var.subnet_cidrs.account1
  az_id          = var.az_id
  ami_id         = var.ami_id
  public_key     = var.public_key
  peer_cidrs     = local.peer_cidrs
  peer_ports     = local.peer_ports
  bastion_ip     = local.bastion.private_ip
}
module "account2" {
  source         = "./modules/db-account"
  providers      = { aws = aws.account2 }
  name           = "${var.name}2"
  account        = "account-2"
  node_names     = ["postgresql-3"]
  vpc_id         = local.platform.account_links["account-2"].vpc_id
  route_table_id = local.platform.account_links["account-2"].route_table_ids.private_primary
  subnet_cidr    = var.subnet_cidrs.account2
  az_id          = var.az_id
  ami_id         = var.ami_id
  public_key     = var.public_key
  peer_cidrs     = local.peer_cidrs
  peer_ports     = local.peer_ports
  bastion_ip     = local.bastion.private_ip
}
# Append standalone rules only. Do not change inline platform rules or attach a new SG.
resource "aws_vpc_security_group_ingress_rule" "bastion_proxy" {
  provider          = aws.account1
  for_each          = toset(["postgresql-1", "postgresql-2", "postgresql-3"])
  security_group_id = one(data.aws_instance.bastion.vpc_security_group_ids)
  cidr_ipv4         = "${local.nodes[each.key].private_ip}/32"
  ip_protocol       = "tcp"
  from_port         = 3128
  to_port           = 3128
  description       = "Standalone PostgreSQL download proxy ${each.key}"
}
resource "aws_vpc_security_group_egress_rule" "bastion_db_ssh" {
  provider          = aws.account1
  for_each          = toset(["postgresql-1", "postgresql-2", "postgresql-3"])
  security_group_id = one(data.aws_instance.bastion.vpc_security_group_ids)
  cidr_ipv4         = "${local.nodes[each.key].private_ip}/32"
  ip_protocol       = "tcp"
  from_port         = 27
  to_port           = 27
  description       = "Standalone PostgreSQL management ${each.key}"
}
