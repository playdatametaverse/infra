mock_provider "aws" {
  alias = "account1"
  mock_data "aws_region" { defaults = { region = "ap-northeast-2" } }
  mock_resource "aws_s3_bucket" { defaults = { arn = "arn:aws:s3:::metaverse-fixture", id = "metaverse-fixture" } }
  mock_resource "aws_security_group" { defaults = { id = "sg-0123456789abcdef1" } }
  mock_resource "aws_instance" { defaults = { id = "i-0123456789abcdef1", private_ip = "10.81.10.10", availability_zone = "ap-northeast-2a" } }
  mock_resource "aws_subnet" { defaults = { id = "subnet-0123456789abcdef1" } }
  mock_resource "aws_vpc" { defaults = { id = "vpc-0123456789abcdef1" } }
  mock_resource "aws_eip" { defaults = { id = "eipalloc-0123456789abcdef1", public_ip = "203.0.113.21" } }
  mock_resource "aws_vpc_endpoint" { defaults = { prefix_list_id = "pl-01234567" } }
}
mock_provider "aws" {
  alias = "account2"
  mock_data "aws_region" { defaults = { region = "ap-northeast-2" } }
  mock_resource "aws_iam_role" { defaults = { arn = "arn:aws:iam::222222222222:role/fixture" } }
  mock_resource "aws_s3_bucket" { defaults = { arn = "arn:aws:s3:::metaverse-fixture", id = "metaverse-fixture" } }
  mock_resource "aws_security_group" { defaults = { id = "sg-0123456789abcdef2" } }
  mock_resource "aws_instance" { defaults = { id = "i-0123456789abcdef2", private_ip = "10.82.10.10", availability_zone = "ap-northeast-2a" } }
  mock_resource "aws_subnet" { defaults = { id = "subnet-0123456789abcdef2" } }
  mock_resource "aws_vpc" { defaults = { id = "vpc-0123456789abcdef2" } }
  mock_resource "aws_eip" { defaults = { id = "eipalloc-0123456789abcdef2", public_ip = "203.0.113.22" } }
  mock_resource "aws_vpc_endpoint" { defaults = { prefix_list_id = "pl-01234567" } }
}
mock_provider "aws" {
  alias = "account3"
  mock_data "aws_region" { defaults = { region = "ap-northeast-2" } }
  mock_data "aws_ami" { defaults = { root_device_name = "/dev/sda1" } }
  mock_resource "aws_iam_role" { defaults = { arn = "arn:aws:iam::333333333333:role/fixture" } }
  mock_resource "aws_launch_template" { defaults = { id = "lt-0123456789abcdef0", arn = "arn:aws:ec2:ap-northeast-2:333333333333:launch-template/lt-0123456789abcdef0", latest_version = 1 } }
  mock_resource "aws_s3_bucket" { defaults = { arn = "arn:aws:s3:::metaverse-fixture", id = "metaverse-fixture" } }
  mock_resource "aws_security_group" { defaults = { id = "sg-0123456789abcdef3" } }
  mock_resource "aws_instance" { defaults = { id = "i-0123456789abcdef3", private_ip = "10.83.10.10", availability_zone = "ap-northeast-2a" } }
  mock_resource "aws_subnet" { defaults = { id = "subnet-0123456789abcdef3" } }
  mock_resource "aws_vpc" { defaults = { id = "vpc-0123456789abcdef3" } }
  mock_resource "aws_eip" { defaults = { id = "eipalloc-0123456789abcdef3", public_ip = "203.0.113.23" } }
  mock_resource "aws_vpc_endpoint" { defaults = { prefix_list_id = "pl-01234567" } }
}
mock_provider "aws" {
  alias = "account4"
  mock_data "aws_region" { defaults = { region = "ap-northeast-2" } }
  mock_data "aws_ami" { defaults = { root_device_name = "/dev/sda1" } }
  mock_resource "aws_iam_role" { defaults = { arn = "arn:aws:iam::444444444444:role/fixture" } }
  mock_resource "aws_launch_template" { defaults = { id = "lt-0123456789abcdef0", arn = "arn:aws:ec2:ap-northeast-2:444444444444:launch-template/lt-0123456789abcdef0", latest_version = 1 } }
  mock_resource "aws_s3_bucket" { defaults = { arn = "arn:aws:s3:::metaverse-fixture", id = "metaverse-fixture" } }
  mock_resource "aws_security_group" { defaults = { id = "sg-0123456789abcdef4" } }
  mock_resource "aws_instance" { defaults = { id = "i-0123456789abcdef4", private_ip = "10.84.10.10", availability_zone = "ap-northeast-2a" } }
  mock_resource "aws_subnet" { defaults = { id = "subnet-0123456789abcdef4" } }
  mock_resource "aws_vpc" { defaults = { id = "vpc-0123456789abcdef4" } }
  mock_resource "aws_eip" { defaults = { id = "eipalloc-0123456789abcdef4", public_ip = "203.0.113.24" } }
  mock_resource "aws_vpc_endpoint" { defaults = { prefix_list_id = "pl-01234567" } }
}
mock_provider "aws" {
  alias = "account5"
  mock_data "aws_region" { defaults = { region = "ap-northeast-2" } }
  mock_data "aws_ami" { defaults = { root_device_name = "/dev/sda1" } }
  mock_resource "aws_iam_role" { defaults = { arn = "arn:aws:iam::555555555555:role/fixture" } }
  mock_resource "aws_launch_template" { defaults = { id = "lt-0123456789abcdef0", arn = "arn:aws:ec2:ap-northeast-2:555555555555:launch-template/lt-0123456789abcdef0", latest_version = 1 } }
  mock_resource "aws_s3_bucket" { defaults = { arn = "arn:aws:s3:::metaverse-fixture", id = "metaverse-fixture" } }
  mock_resource "aws_security_group" { defaults = { id = "sg-0123456789abcdef5" } }
  mock_resource "aws_instance" { defaults = { id = "i-0123456789abcdef5", private_ip = "10.85.10.10", availability_zone = "ap-northeast-2a" } }
  mock_resource "aws_subnet" { defaults = { id = "subnet-0123456789abcdef5" } }
  mock_resource "aws_vpc" { defaults = { id = "vpc-0123456789abcdef5" } }
  mock_resource "aws_eip" { defaults = { id = "eipalloc-0123456789abcdef5", public_ip = "203.0.113.25" } }
  mock_resource "aws_vpc_endpoint" { defaults = { prefix_list_id = "pl-01234567" } }
}

variables {
  name = "metaverse-test"
  accounts = {
    account-1 = { id = "111111111111", profile = "fixture-1", vpc_cidr = "10.81.0.0/16" }
    account-2 = { id = "222222222222", profile = "fixture-2", vpc_cidr = "10.82.0.0/16" }
    account-3 = { id = "333333333333", profile = "fixture-3", vpc_cidr = "10.83.0.0/16" }
    account-4 = { id = "444444444444", profile = "fixture-4", vpc_cidr = "10.84.0.0/16" }
    account-5 = { id = "555555555555", profile = "fixture-5", vpc_cidr = "10.85.0.0/16" }
  }
  az_id             = "apne2-az1"
  ami_id            = "ami-0123456789abcdef0"
  public_key        = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA fixture-only"
  root_volume_gib   = { nginx = 20, bastion = 20, control = 40, worker = 50 }
  admin_cidrs       = ["203.0.113.10/32"]
  web_client_cidrs  = ["203.0.113.66/32", "203.0.113.67/32", "203.0.113.68/32", "203.0.113.69/32", "203.0.113.70/32", "203.0.113.71/32", "203.0.113.72/32"]
  home_public_cidrs = ["198.51.100.10/32"]
  data_bucket_name  = "metaverse-fixture"
  generation        = "fixture-01"
  release           = "fixture-v1"
}

run "fixed_capacity_and_permissions" {
  command = apply
  assert {
    condition     = !output.autoscaler.enabled && length(output.autoscaler.accounts) == 0 && length(aws_iam_instance_profile.autoscaler) == 0 && length(aws_vpc_security_group_ingress_rule.autoscaler_bastion) == 0
    error_message = "Existing tfvars must not enable scaler IAM or management access."
  }
  assert {
    condition     = length(output.inventory.nodes) == 6 && output.inventory.nodes.control.instance_type == "t3.2xlarge" && output.inventory.nodes.bastion.instance_type == "t3.small"
    error_message = "The platform must create only the agreed six fixed instances."
  }
  assert {
    condition     = alltrue([for node in values(output.inventory.nodes) : node.cpu_credits == "standard"])
    error_message = "Every fixed node must reject surplus CPU-credit billing."
  }
  assert {
    condition     = length(module.account1.nat_gateway_ids) == 0 && alltrue([for ids in [module.account2.nat_gateway_ids, module.account3.nat_gateway_ids, module.account4.nat_gateway_ids, module.account5.nat_gateway_ids] : length(ids) == 1])
    error_message = "Exactly four NAT gateways, one in each private workload VPC, are required."
  }
  assert {
    condition     = alltrue([for link in values(output.account_links) : toset(keys(link.subnet_ids)) == toset(["public_primary", "private_primary"])])
    error_message = "Do not accidentally create the original second AZ."
  }
  assert {
    condition     = length(output.future_worker_inputs) == 3 && alltrue([for node in values(output.future_worker_inputs) : node.tags.Capacity == "dynamic" && node.cpu_credits == "standard" && !node.swap_enabled && node.kubelet_fail_swap_on])
    error_message = "Future autoscaling must inherit the billing and no-swap requirements."
  }
  assert {
    condition     = length(module.data_lake.access_paths.explorer.write) == 0 && toset(module.data_lake.access_paths.deploy.write) == toset(["apps/fixture-v1"])
    error_message = "Explorer must be read-only and PC deployment restricted to the release code prefix."
  }
  assert {
    condition     = !strcontains(module.data_lake.policy_json.explorer, "s3:PutObject") && !strcontains(module.data_lake.policy_json.explorer, "s3:DeleteObject") && !strcontains(module.data_lake.policy_json.deploy, "s3:DeleteObject")
    error_message = "Read-only and release-publisher roles must not gain deletion rights."
  }
  assert {
    condition     = !strcontains(module.data_lake.policy_json.bronze, "tables/fixture-01/gold") && strcontains(module.data_lake.policy_json.gold, "state/fixture-01/gold-batches")
    error_message = "Keep Bronze isolated while permitting Gold's durable completion ledger."
  }
  assert {
    condition     = alltrue([for rule in values(module.rules1.public_ingress) : rule.port != var.ports.ssh || rule.cidr != "0.0.0.0/0"]) && length(module.rules1.public_ingress) == 22
    error_message = "Do not expose management SSH publicly or omit the agreed ingress paths."
  }
  assert {
    condition     = toset([for rule in values(module.rules1.public_ingress) : rule.cidr if rule.port == 80]) == var.web_client_cidrs && module.rules1.public_ingress["web-https"].cidr == "0.0.0.0/0"
    error_message = "HTTP must allow only service clients; HTTPS must remain reachable for public OIDC documents."
  }
  assert {
    condition     = toset(output.inventory.nginx_requirements.service_allowed_cidrs) == var.web_client_cidrs && output.inventory.nginx_requirements.public_oidc_documents_only && output.inventory.nginx_requirements.restrict_services_before_proxy
    error_message = "The Nginx handoff must retain the service allowlist and require enforcement before proxying."
  }
  assert {
    condition     = toset([for key, rule in module.rules1.public_ingress : rule.cidr if startswith(key, "admin-")]) == var.admin_cidrs && toset([for key, rule in module.rules1.public_ingress : rule.cidr if startswith(key, "home-")]) == var.home_public_cidrs
    error_message = "Web client addresses must not leak into administrator or home WireGuard ingress."
  }
}
run "reject_unlimited" {
  command = plan
  variables { cpu_credits = "unlimited" }
  expect_failures = [var.cpu_credits]
}
run "private_kafka_proxy_contract" {
  command = apply
  assert {
    condition = length(local.kafka_proxy_ingress) == 9 && alltrue([
      for rule in values(local.kafka_proxy_ingress) :
      contains(output.inventory.kafka_proxy.allowed_cidrs, rule.cidr) && contains(values(var.kafka_proxy_ports), rule.port)
    ])
    error_message = "All three brokers must be reachable only from the three worker subnets."
  }
  assert {
    condition = alltrue([for account in local.worker_accounts :
      alltrue([for broker, port in var.kafka_proxy_ports : local.egress[account]["kafka-${broker}"].port == port && local.egress[account]["kafka-${broker}"].cidr == local.bastion_cidr]) &&
      !contains(keys(local.egress[account]), "wireguard")
    ]) && alltrue([for key in keys(local.ingress["account-1"]) : !startswith(key, "worker-wg-")])
    error_message = "Workers use private TCP relay endpoints, never WireGuard."
  }
  assert {
    condition = length(split(",", output.inventory.kafka_proxy.bootstrap_servers)) == 3 && alltrue([
      for worker in values(output.future_worker_inputs) : !worker.wireguard_required && worker.kafka_bootstrap_servers == output.inventory.kafka_proxy.bootstrap_servers
    ])
    error_message = "Fixed and future workers must share the same broker endpoints."
  }
}
run "reject_duplicate_kafka_ports" {
  command = plan
  variables { kafka_proxy_ports = { "201" = 19092, "202" = 19092, "203" = 19094 } }
  expect_failures = [var.kafka_proxy_ports]
}
run "reject_public_admin" {
  command = plan
  variables { admin_cidrs = ["0.0.0.0/0"] }
  expect_failures = [var.admin_cidrs]
}
run "reject_public_web_clients" {
  command = plan
  variables { web_client_cidrs = ["0.0.0.0/0"] }
  expect_failures = [var.web_client_cidrs]
}
run "prepare_autoscaler_without_launching_workers" {
  command = apply
  variables {
    enable_autoscaler         = true
    autoscaler_ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA dedicated-fixture"
  }
  assert {
    condition     = length(output.inventory.nodes) == 6 && output.autoscaler.max_extra_workers == 3 && toset(keys(output.autoscaler.accounts)) == toset(["account-3", "account-4", "account-5"]) && alltrue([for account in values(output.autoscaler.accounts) : account.instance_type == "t3.medium" && account.max_extra_workers == 1 && account.launch_template_version == "1"])
    error_message = "Prepare three templates only; keep six fixed instances."
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.autoscaler_bastion[0].cidr_ipv4 == local.control_cidr && aws_vpc_security_group_egress_rule.autoscaler_bastion[0].cidr_ipv4 == local.bastion_cidr && aws_vpc_security_group_ingress_rule.autoscaler_bastion[0].from_port == 27 && aws_vpc_security_group_egress_rule.autoscaler_bastion[0].to_port == 27
    error_message = "Controller SSH must target the bastion, with /32 restrictions."
  }
  assert {
    condition     = alltrue([for key, account in output.autoscaler.accounts : startswith(account.role_arn, "arn:aws:iam::${var.accounts[key].id}:")]) && length(distinct([for account in values(output.autoscaler.accounts) : account.role_arn])) == 3
    error_message = "Each worker role must belong to its own account, not the controller account."
  }
  assert {
    condition     = length(aws_iam_instance_profile.autoscaler) == 1 && jsondecode(aws_iam_role_policy.autoscaler[0].policy).Statement[0].Action == "sts:AssumeRole" && length(jsondecode(aws_iam_role_policy.autoscaler[0].policy).Statement[0].Resource) == 3 && alltrue([for account in values(output.future_worker_inputs) : endswith(account.key_name, "-autoscaler") && account.instance_type == "t3.medium"])
    error_message = "Controller needs only the three worker roles and a dedicated worker SSH key."
  }
}
run "reject_enabled_scaler_without_public_key" {
  command = plan
  variables { enable_autoscaler = true }
  expect_failures = [var.autoscaler_ssh_public_key]
}
