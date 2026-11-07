mock_provider "aws" {}

run "protocols_and_ranges" {
  command = plan
  variables {
    public_ingress = {
      wireguard = { group_id = "sg-0123456789abcdef0", cidr = "203.0.113.10/32", port = 51825, protocol = "udp" }
      legacy    = { group_id = "sg-0123456789abcdef0", cidr = "203.0.113.10/32", port = 27 }
    }
    ingress = {
      range = { group_id = "sg-0123456789abcdef0", peer_id = "sg-0123456789abcdef1", port = 30000, to_port = 30010 }
    }
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.public["wireguard"].ip_protocol == "udp" && aws_vpc_security_group_ingress_rule.public["wireguard"].to_port == 51825
    error_message = "WireGuard must remain UDP on its configured port."
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.public["legacy"].ip_protocol == "tcp" && aws_vpc_security_group_ingress_rule.public["legacy"].to_port == 27
    error_message = "Original single TCP port inputs must remain compatible."
  }
  assert {
    condition     = aws_vpc_security_group_ingress_rule.peer["range"].to_port == 30010
    error_message = "Explicit ranges must preserve their upper port."
  }
}

run "reject_reversed_range" {
  command = plan
  variables {
    public_egress = {
      invalid = { group_id = "sg-0123456789abcdef0", cidr = "10.0.0.0/16", port = 100, to_port = 99 }
    }
  }
  expect_failures = [terraform_data.validate]
}

run "reject_all_protocols" {
  command = plan
  variables {
    public_ingress = {
      invalid = { group_id = "sg-0123456789abcdef0", cidr = "0.0.0.0/0", port = 1, protocol = "-1" }
    }
  }
  expect_failures = [terraform_data.validate]
}
