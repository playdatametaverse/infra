terraform {
  required_version = ">= 1.11, < 2.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

variable "project" { type = string }
variable "account_key" { type = string }
variable "account_id" { type = string }
variable "region" { type = string }
variable "controller_role_arn" { type = string }
variable "ami_id" { type = string }
variable "subnet_id" { type = string }
variable "security_group_id" { type = string }
variable "public_key" { type = string }
variable "ssh_port" { type = number }
variable "root_gib" { type = number }

locals {
  name    = "${var.project}${trimprefix(var.account_key, "account-")}-worker-extra"
  ec2_arn = "arn:aws:ec2:${var.region}:${var.account_id}"
  worker_tags = {
    Name = local.name, Project = var.project, Account = var.account_key,
    Role = "worker", Capacity = "dynamic", ManagedBy = "autoscaler"
  }
}

data "aws_ami" "worker" {
  filter {
    name   = "image-id"
    values = [var.ami_id]
  }
}

resource "aws_key_pair" "worker" {
  key_name   = "${var.project}-${var.account_key}-autoscaler"
  public_key = var.public_key
}

# Bootstrap SSH only. Kubernetes installation/join remains Ansible's responsibility.
resource "aws_launch_template" "worker" {
  name                   = local.name
  image_id               = var.ami_id
  instance_type          = "t3.medium"
  key_name               = aws_key_pair.worker.key_name
  update_default_version = true
  credit_specification { cpu_credits = "standard" }
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }
  network_interfaces {
    device_index                = 0
    subnet_id                   = var.subnet_id
    security_groups             = [var.security_group_id]
    associate_public_ip_address = false
    delete_on_termination       = true
  }
  block_device_mappings {
    device_name = data.aws_ami.worker.root_device_name
    ebs {
      volume_type           = "gp3"
      volume_size           = var.root_gib
      encrypted             = true
      delete_on_termination = true
    }
  }
  dynamic "tag_specifications" {
    for_each = toset(["instance", "volume", "network-interface"])
    content {
      resource_type = tag_specifications.value
      tags          = local.worker_tags
    }
  }
  user_data = base64encode("#cloud-config\n${jsonencode({
    write_files = [
      { path = "/etc/aws-infra/node.json", permissions = "0644", content = jsonencode({ name = local.name, role = "worker", account = var.account_key, capacity = "dynamic" }) },
      { path = "/etc/ssh/sshd_config.d/00-project-port.conf", permissions = "0644", content = "Port ${var.ssh_port}\n" },
      { path = "/etc/systemd/system/ssh.socket.d/port.conf", permissions = "0644", content = "[Socket]\nListenStream=\nListenStream=0.0.0.0:${var.ssh_port}\nListenStream=[::]:${var.ssh_port}\n" }
    ]
    runcmd = [
      ["install", "-d", "-m", "0755", "/run/sshd"], ["sshd", "-t"],
      ["systemctl", "daemon-reload"],
      ["sh", "-c", "if systemctl is-active --quiet ssh.socket; then systemctl restart ssh.socket; fi"],
      ["systemctl", "restart", "ssh.service"]
    ]
  })}")
  tags = { Name = local.name, Capacity = "template" }
}

resource "aws_iam_role" "worker" {
  name = "${var.project}-${var.account_key}-autoscaler"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Principal = { AWS = var.controller_role_arn } }]
  })
}

locals {
  # Only resources from this template can be used. Type and required instance tags
  # are checked separately because these conditions do not apply to every ARN.
  policy = {
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "ReadInventory", Effect = "Allow",
        Action   = ["ec2:DescribeInstances", "ec2:DescribeInstanceStatus", "ec2:DescribeLaunchTemplates", "ec2:DescribeLaunchTemplateVersions", "ec2:DescribeVolumes"],
        Resource = "*", Condition = { StringEquals = { "aws:RequestedRegion" = var.region } }
      },
      {
        Sid = "LaunchTemplateResources", Effect = "Allow", Action = "ec2:RunInstances",
        Resource = [
          "arn:aws:ec2:${var.region}::image/${var.ami_id}",
          "${local.ec2_arn}:subnet/${var.subnet_id}", "${local.ec2_arn}:security-group/${var.security_group_id}",
          "${local.ec2_arn}:key-pair/${aws_key_pair.worker.key_name}",
          "${local.ec2_arn}:network-interface/*", "${local.ec2_arn}:volume/*"
        ],
        Condition = {
          ArnEquals = { "ec2:LaunchTemplate" = aws_launch_template.worker.arn }
          Bool      = { "ec2:IsLaunchTemplateResource" = "true" }
        }
      },
      {
        Sid = "LaunchMediumWorker", Effect = "Allow", Action = "ec2:RunInstances", Resource = "${local.ec2_arn}:instance/*",
        Condition = {
          ArnEquals = { "ec2:LaunchTemplate" = aws_launch_template.worker.arn }
          StringEquals = merge(
            { "ec2:InstanceType" = "t3.medium", "ec2:InstanceMarketType" = "on-demand" },
            { for key in ["Project", "Account", "Role", "Capacity", "ManagedBy"] : "aws:RequestTag/${key}" => local.worker_tags[key] }
          )
        }
      },
      {
        Sid       = "TagOnlyDuringLaunch", Effect = "Allow", Action = "ec2:CreateTags",
        Resource  = ["${local.ec2_arn}:instance/*", "${local.ec2_arn}:volume/*", "${local.ec2_arn}:network-interface/*"],
        Condition = { StringEquals = { "ec2:CreateAction" = "RunInstances" } }
      },
      {
        Sid       = "TerminateOnlyDynamicWorkers", Effect = "Allow", Action = "ec2:TerminateInstances", Resource = "${local.ec2_arn}:instance/*",
        Condition = { StringEquals = { for key in ["Project", "Account", "Role", "Capacity", "ManagedBy"] : "ec2:ResourceTag/${key}" => local.worker_tags[key] } }
      },
      {
        Sid = "UseApprovedTemplate", Effect = "Allow", Action = "ec2:RunInstances", Resource = aws_launch_template.worker.arn
      }
    ]
  }
}
resource "aws_iam_role_policy" "worker" {
  name   = "manage-dynamic-worker"
  role   = aws_iam_role.worker.id
  policy = jsonencode(local.policy)
}

output "config" {
  value = {
    account_id         = var.account_id, role_arn = aws_iam_role.worker.arn,
    launch_template_id = aws_launch_template.worker.id, launch_template_version = tostring(aws_launch_template.worker.latest_version),
    instance_type      = "t3.medium", max_extra_workers = 1, tags = local.worker_tags,
    key_name           = aws_key_pair.worker.key_name, subnet_id = var.subnet_id, security_group_id = var.security_group_id
  }
}
output "policy_json" { value = aws_iam_role_policy.worker.policy }
