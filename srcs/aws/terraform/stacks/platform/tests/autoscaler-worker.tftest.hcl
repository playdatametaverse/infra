mock_provider "aws" {
  mock_data "aws_ami" { defaults = { root_device_name = "/dev/sda1" } }
  mock_resource "aws_launch_template" { defaults = { id = "lt-0123456789abcdef0", arn = "arn:aws:ec2:ap-northeast-2:333333333333:launch-template/lt-0123456789abcdef0", latest_version = 1 } }
  mock_resource "aws_iam_role" { defaults = { arn = "arn:aws:iam::333333333333:role/metaverse-autoscaler" } }
}
variables {
  project             = "metaverse-test"
  account_key         = "account-3"
  account_id          = "333333333333"
  region              = "ap-northeast-2"
  controller_role_arn = "arn:aws:iam::222222222222:role/metaverse-autoscaler-controller"
  ami_id              = "ami-0123456789abcdef0"
  subnet_id           = "subnet-0123456789abcdef0"
  security_group_id   = "sg-0123456789abcdef0"
  public_key          = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA fixture-only"
  ssh_port            = 27
  root_gib            = 50
}
run "private_standard_medium_template" {
  command = apply
  module {
    source = "../../modules/autoscaler-worker"
  }
  assert {
    condition     = aws_launch_template.worker.instance_type == "t3.medium" && aws_launch_template.worker.credit_specification[0].cpu_credits == "standard"
    error_message = "Only Standard t3.medium capacity is approved."
  }
  assert {
    condition     = !one(aws_launch_template.worker.network_interfaces).associate_public_ip_address && one(aws_launch_template.worker.network_interfaces).subnet_id == var.subnet_id && toset(one(aws_launch_template.worker.network_interfaces).security_groups) == toset([var.security_group_id])
    error_message = "Use the existing private worker network with no public IP."
  }
  assert {
    condition     = one(one(aws_launch_template.worker.block_device_mappings).ebs).delete_on_termination && one(one(aws_launch_template.worker.block_device_mappings).ebs).encrypted && one(one(aws_launch_template.worker.block_device_mappings).ebs).volume_size == 50 && one(one(aws_launch_template.worker.block_device_mappings).ebs).volume_type == "gp3"
    error_message = "Root EBS must be encrypted gp3 and deleted on termination."
  }
  assert {
    condition     = aws_launch_template.worker.metadata_options[0].http_tokens == "required" && aws_launch_template.worker.metadata_options[0].http_put_response_hop_limit == 1 && length(aws_launch_template.worker.iam_instance_profile) == 0
    error_message = "Do not propagate the controller's IAM credentials to workers."
  }
  assert {
    condition     = strcontains(base64decode(aws_launch_template.worker.user_data), "0.0.0.0:27") && strcontains(base64decode(aws_launch_template.worker.user_data), "[::]:27") && !strcontains(base64decode(aws_launch_template.worker.user_data), "kubeadm")
    error_message = "Bootstrap dual-stack SSH only; never embed a join token."
  }
  assert {
    condition     = alltrue([for tags in aws_launch_template.worker.tag_specifications : tags.tags.Capacity == "dynamic" && tags.tags.ManagedBy == "autoscaler" && tags.tags.Account == var.account_key])
    error_message = "Instance, volume and NIC must share ownership tags."
  }
  assert {
    condition     = jsondecode(aws_iam_role.worker.assume_role_policy).Statement[0].Principal.AWS == var.controller_role_arn && !strcontains(output.policy_json, "iam:PassRole") && !strcontains(output.policy_json, "ec2:Modify")
    error_message = "Trust only the controller and do not allow role passing or instance/template modification."
  }
  assert {
    condition     = local.policy.Statement[4].Condition.StringEquals["ec2:ResourceTag/Capacity"] == "dynamic" && local.policy.Statement[4].Condition.StringEquals["ec2:ResourceTag/Project"] == var.project && local.policy.Statement[4].Condition.StringEquals["ec2:ResourceTag/Account"] == var.account_key && local.policy.Statement[3].Condition.StringEquals["ec2:CreateAction"] == "RunInstances"
    error_message = "Fixed nodes must not be terminated or retagged by this role."
  }
  assert {
    condition     = local.policy.Statement[1].Condition.Bool["ec2:IsLaunchTemplateResource"] == "true" && local.policy.Statement[2].Condition.StringEquals["ec2:InstanceType"] == "t3.medium" && local.policy.Statement[2].Condition.StringEquals["aws:RequestTag/Capacity"] == "dynamic"
    error_message = "Creation must use the approved template and dynamic medium tags."
  }
}
