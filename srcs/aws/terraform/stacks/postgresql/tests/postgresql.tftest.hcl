mock_provider "aws" {
  mock_data "aws_subnet" {
    defaults = { vpc_id = "vpc-0123456789abcdef0", availability_zone_id = "apne2-az1", map_public_ip_on_launch = false }
  }
  mock_resource "aws_security_group" { defaults = { id = "sg-0123456789abcdef0" } }
  mock_resource "aws_instance" { defaults = { id = "i-0123456789abcdef0", private_ip = "10.82.10.20", availability_zone = "ap-northeast-2a" } }
  mock_resource "aws_ebs_volume" { defaults = { id = "vol-0123456789abcdef0" } }
}
variables {
  name         = "metaverse-test"
  region       = "ap-northeast-2"
  profile      = "fixture-account-2"
  account_id   = "222222222222"
  vpc_id       = "vpc-0123456789abcdef0"
  subnet_id    = "subnet-0123456789abcdef0"
  az_id        = "apne2-az1"
  ami_id       = "ami-0123456789abcdef0"
  public_key   = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA fixture-only"
  root_gib     = 20
  data_gib     = 50
  bastion_cidr = "10.81.0.10/32"
  client_cidrs = ["10.81.0.10/32"]
}
run "optional_database_only" {
  command = apply
  assert {
    condition     = length(output.inventory.nodes) == 3 && alltrue([for node in values(output.inventory.nodes) : node.instance_type == "t3.small" && node.cpu_credits == "standard" && node.public_ip == null && length(node.data_volumes) == 1])
    error_message = "Optional DB must contain three private t3.small Standard nodes, each with its own data volume."
  }
  assert {
    condition     = length(module.rules.ingress) == 4 && alltrue([for rule in values(module.rules.public_ingress) : rule.cidr != "0.0.0.0/0"])
    error_message = "PostgreSQL cluster ports must stay private."
  }
}
run "reject_unlimited" {
  command = plan
  variables { cpu_credits = "unlimited" }
  expect_failures = [var.cpu_credits]
}
run "reject_public_database" {
  command = plan
  variables { client_cidrs = ["0.0.0.0/0"] }
  expect_failures = [var.client_cidrs]
}
