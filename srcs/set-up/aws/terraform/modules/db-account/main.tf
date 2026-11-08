terraform {
  required_providers { aws = { source = "hashicorp/aws", version = "~> 6.68" } }
}
variable "name" { type = string }
variable "account" { type = string }
variable "node_names" { type = set(string) }
variable "vpc_id" { type = string }
variable "route_table_id" { type = string }
variable "subnet_cidr" { type = string }
variable "az_id" { type = string }
variable "ami_id" { type = string }
variable "public_key" { type = string }
variable "peer_cidrs" { type = list(string) }
variable "peer_ports" { type = map(number) }
variable "bastion_ip" { type = string }
data "aws_route_table" "existing" { route_table_id = var.route_table_id }
data "aws_ami" "ubuntu" {
  owners = ["099720109477"]
  filter {
    name   = "image-id"
    values = [var.ami_id]
  }
}
resource "aws_subnet" "db" {
  vpc_id                  = var.vpc_id
  cidr_block              = var.subnet_cidr
  availability_zone_id    = var.az_id
  map_public_ip_on_launch = false
  tags                    = { Name = "${var.name}-postgresql-private" }
  lifecycle {
    precondition {
      condition     = data.aws_route_table.existing.vpc_id == var.vpc_id
      error_message = "The reused private route table must belong to this VPC."
    }
    precondition {
      condition     = data.aws_ami.ubuntu.architecture == "x86_64" && can(regex("ubuntu-noble-24.04", data.aws_ami.ubuntu.name))
      error_message = "Use an official Ubuntu 24.04 amd64 AMI."
    }
  }
}
resource "aws_route_table_association" "db" {
  subnet_id      = aws_subnet.db.id
  route_table_id = var.route_table_id
}
resource "aws_security_group" "db" {
  name_prefix = "${var.name}-standalone-pg-"
  vpc_id      = var.vpc_id
  description = "Standalone PostgreSQL: private peer traffic and bastion SSH only"
  tags        = { Name = "${var.name}-postgresql" }
}
module "compute" {
  source      = "../compute"
  name        = var.name
  ami_id      = var.ami_id
  key_name    = "${var.name}-standalone-postgresql"
  public_key  = var.public_key
  ssh_port    = 27
  cpu_credits = "standard"
  subnet_ids  = { private_primary = aws_subnet.db.id }
  sg_ids      = { postgresql = aws_security_group.db.id }
  nodes = { for n in var.node_names : n => {
    role       = "postgresql", account = var.account, instance_type = "t3.small",
    az         = "primary", subnet_tier = "private", public_ip = false, root_gib = 20,
    data_disks = { postgres = { type = "gp3", size_gib = 50, device_name = "/dev/sdf" } }
  } }
}
# Stable keys let Terraform plan before the three private IPs exist.
locals {
  peer_rules = merge([for index in range(3) : {
    for name, port in var.peer_ports : "${index}-${name}" => { cidr = var.peer_cidrs[index], port = port }
  }]...)
}
resource "aws_vpc_security_group_ingress_rule" "peer" {
  for_each          = local.peer_rules
  security_group_id = aws_security_group.db.id
  cidr_ipv4         = each.value.cidr
  ip_protocol       = "tcp"
  from_port         = each.value.port
  to_port           = each.value.port
}
resource "aws_vpc_security_group_egress_rule" "peer" {
  for_each          = local.peer_rules
  security_group_id = aws_security_group.db.id
  cidr_ipv4         = each.value.cidr
  ip_protocol       = "tcp"
  from_port         = each.value.port
  to_port           = each.value.port
}
resource "aws_vpc_security_group_ingress_rule" "ssh" {
  security_group_id = aws_security_group.db.id
  cidr_ipv4         = "${var.bastion_ip}/32"
  ip_protocol       = "tcp"
  from_port         = 27
  to_port           = 27
}
resource "aws_vpc_security_group_egress_rule" "proxy" {
  security_group_id = aws_security_group.db.id
  cidr_ipv4         = "${var.bastion_ip}/32"
  ip_protocol       = "tcp"
  from_port         = 3128
  to_port           = 3128
}
output "instances" { value = module.compute.instances }
output "subnet_id" { value = aws_subnet.db.id }
