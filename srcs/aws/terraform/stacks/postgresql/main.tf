terraform {
  required_version = ">= 1.11, < 2.0"
  backend "s3" {}
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}
variable "name" { type = string }
variable "region" { type = string }
variable "profile" { type = string }
variable "account_id" {
  type = string
  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "Use the confirmed account-2 ID."
  }
}
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "az_id" { type = string }
variable "ami_id" { type = string }
variable "public_key" { type = string }
variable "cpu_credits" {
  type    = string
  default = "standard"
  validation {
    condition     = var.cpu_credits == "standard"
    error_message = "Unlimited is prohibited: CPU-credit surplus charges must not occur."
  }
}
variable "root_gib" {
  type    = number
  default = 20
  validation {
    condition     = var.root_gib >= 20 && floor(var.root_gib) == var.root_gib
    error_message = "Set an explicit root volume size of at least 20 GiB."
  }
}
variable "data_gib" {
  type    = number
  default = 50
  validation {
    condition     = var.data_gib > 0 && floor(var.data_gib) == var.data_gib
    error_message = "Set an explicit positive data volume size."
  }
}
variable "bastion_cidr" {
  type = string
  validation {
    condition     = can(cidrnetmask(var.bastion_cidr)) && endswith(var.bastion_cidr, "/32")
    error_message = "Use the existing bastion private IPv4 /32."
  }
}
variable "client_cidrs" {
  description = "Confirmed source CIDRs observed after the migration tunnel/gateway, for app HAProxy and CDC."
  type        = set(string)
  validation {
    condition     = length(var.client_cidrs) > 0 && alltrue([for c in var.client_cidrs : can(cidrnetmask(c)) && !endswith(c, "/0")])
    error_message = "Explicitly specify app/CDC client sources. Never expose PostgreSQL to 0.0.0.0/0."
  }
}
variable "ports" {
  type    = object({ ssh = number, postgresql = number, patroni = number, etcd_client = number, etcd_peer = number, node_exporter = number })
  default = { ssh = 27, postgresql = 5437, patroni = 8013, etcd_client = 2384, etcd_peer = 2385, node_exporter = 9105 }
}
provider "aws" {
  region              = var.region
  profile             = var.profile
  allowed_account_ids = [var.account_id]
  default_tags { tags = { Project = var.name, ManagedBy = "terraform", Stack = "optional-postgresql" } }
}
data "aws_subnet" "existing" { id = var.subnet_id }
resource "terraform_data" "network_guard" {
  lifecycle {
    precondition {
      condition     = data.aws_subnet.existing.vpc_id == var.vpc_id && data.aws_subnet.existing.availability_zone_id == var.az_id && !data.aws_subnet.existing.map_public_ip_on_launch
      error_message = "Use the existing account-2 private subnet in the common physical AZ."
    }
  }
}
module "groups" {
  source = "../../modules/security-groups"
  name   = "${var.name}-postgresql"
  vpc_id = var.vpc_id
  roles  = ["postgresql"]
}
module "compute" {
  source      = "../../modules/compute"
  name        = "${var.name}-postgresql"
  ami_id      = var.ami_id
  key_name    = "${var.name}-postgresql"
  public_key  = var.public_key
  cpu_credits = var.cpu_credits
  ssh_port    = var.ports.ssh
  subnet_ids  = { private_primary = var.subnet_id }
  sg_ids      = module.groups.ids
  nodes = { for i in range(1, 4) : "postgresql-${i}" => {
    role       = "postgresql", account = "account-2", instance_type = "t3.small",
    az         = "primary", subnet_tier = "private", public_ip = false, root_gib = var.root_gib
    data_disks = { postgres = { type = "gp3", size_gib = var.data_gib, device_name = "/dev/sdf" } }
  } }
  depends_on = [terraform_data.network_guard]
}
locals {
  peer_ports    = { postgres = var.ports.postgresql, patroni = var.ports.patroni, etcd_client = var.ports.etcd_client, etcd_peer = var.ports.etcd_peer }
  cluster_rules = { for name, port in local.peer_ports : name => { group_id = module.groups.ids.postgresql, peer_id = module.groups.ids.postgresql, port = port } }
}
module "rules" {
  source  = "../../modules/security-rules"
  ingress = local.cluster_rules
  egress  = local.cluster_rules
  public_ingress = merge(
    {
      ssh     = { group_id = module.groups.ids.postgresql, cidr = var.bastion_cidr, port = var.ports.ssh }
      metrics = { group_id = module.groups.ids.postgresql, cidr = var.bastion_cidr, port = var.ports.node_exporter }
    },
    { for cidr in var.client_cidrs : "postgres-${cidr}" => { group_id = module.groups.ids.postgresql, cidr = cidr, port = var.ports.postgresql } },
    { for cidr in var.client_cidrs : "patroni-${cidr}" => { group_id = module.groups.ids.postgresql, cidr = cidr, port = var.ports.patroni } }
  )
  public_egress = {
    https = { group_id = module.groups.ids.postgresql, cidr = "0.0.0.0/0", port = 443 }
    http  = { group_id = module.groups.ids.postgresql, cidr = "0.0.0.0/0", port = 80 }
  }
}
output "inventory" {
  value = { nodes = module.compute.instances, ports = var.ports, vpc_id = var.vpc_id, subnet_id = var.subnet_id, source_cidrs = var.client_cidrs }
}
