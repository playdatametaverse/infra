mock_provider "aws" {
  alias = "account1"
  mock_data "aws_instance" { defaults = { vpc_security_group_ids = ["sg-0123456789abcdef1"] } }
  mock_data "aws_route_table" { defaults = { vpc_id = "vpc-0123456789abcdef1" } }
  mock_data "aws_ami" { defaults = { architecture = "x86_64", name = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-test" } }
  mock_resource "aws_instance" { defaults = { private_ip = "10.81.20.11", availability_zone = "ap-northeast-2a" } }
}
mock_provider "aws" {
  alias = "account2"
  mock_data "aws_route_table" { defaults = { vpc_id = "vpc-0123456789abcdef2" } }
  mock_data "aws_ami" { defaults = { architecture = "x86_64", name = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-test" } }
  mock_resource "aws_instance" { defaults = { private_ip = "10.82.20.13", availability_zone = "ap-northeast-2a" } }
}
override_data {
  target = data.terraform_remote_state.platform
  values = {
    outputs = {
      inventory = { nodes = { bastion = { id = "i-0123456789abcdef1", private_ip = "10.81.0.10", public_ip = "203.0.113.10" } } }
      account_links = {
        account-1 = { vpc_id = "vpc-0123456789abcdef1", route_table_ids = { private_primary = "rtb-0123456789abcdef1" } }
        account-2 = { vpc_id = "vpc-0123456789abcdef2", route_table_ids = { private_primary = "rtb-0123456789abcdef2" } }
      }
    }
  }
}
override_resource {
  target = module.account1.module.compute.aws_instance.this["postgresql-2"]
  values = { private_ip = "10.81.20.12", availability_zone = "ap-northeast-2a" }
}
variables {
  ami_id     = "ami-0123456789abcdef0"
  public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExampleTestPublicKeyOnlyFixture"
}
run "additional_private_cluster" {
  command = apply
  assert {
    condition     = length(module.account1.instances) == 2 && length(module.account2.instances) == 1
    error_message = "Account placement must be 2 + 1."
  }
  assert {
    condition     = alltrue([for n in values(output.nodes) : n.instance_type == "t3.small" && n.cpu_credits == "standard" && n.public_ip == null && length(n.data_volumes) == 1])
    error_message = "Keep t3.small Standard, one data disk and no public addresses."
  }
  assert {
    condition     = length(distinct(local.peer_cidrs)) == 3 && length(aws_vpc_security_group_ingress_rule.bastion_proxy) == 3 && alltrue([for r in values(aws_vpc_security_group_ingress_rule.bastion_proxy) : r.from_port == 3128 && endswith(r.cidr_ipv4, "/32")])
    error_message = "The proxy must accept only the three distinct DB source addresses."
  }
  assert {
    condition     = length(yamldecode(output.ansible_inventory).all.children.postgresql_stack.children.postgresql.hosts) == 3 && can(yamldecode(output.ansible_inventory).all.children.bastion.hosts["bastion-1"])
    error_message = "Inventory must contain the existing bastion and all three DB nodes."
  }
}
run "reject_broad_subnet" {
  command = plan
  variables { subnet_cidrs = { account1 = "0.0.0.0/0", account2 = "10.82.20.0/24" } }
  expect_failures = [var.subnet_cidrs]
}
