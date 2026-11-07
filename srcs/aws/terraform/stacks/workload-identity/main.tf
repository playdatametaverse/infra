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
    error_message = "Supply the confirmed account-1 ID."
  }
}
variable "issuer_url" {
  type = string
  validation {
    condition     = can(regex("^https://[A-Za-z0-9.-]+(/[A-Za-z0-9_-]+)*$", var.issuer_url))
    error_message = "Use the public HTTPS issuer URL, with no port, trailing slash, query or wildcard."
  }
}
variable "namespace" {
  type = string
  validation {
    condition     = can(regex("^[a-z0-9]([-a-z0-9]*[a-z0-9])?$", var.namespace))
    error_message = "Supply an explicit Kubernetes namespace."
  }
}
variable "service_accounts" {
  type = object({ bronze = string, silver = string, gold = string, explorer = string })
  validation {
    condition     = length(distinct(values(var.service_accounts))) == 4 && alltrue([for sa in values(var.service_accounts) : length(sa) <= 63 && can(regex("^[a-z0-9]([-a-z0-9]*[a-z0-9])?$", sa))])
    error_message = "Use explicit service account names without wildcards."
  }
}
variable "policy_arns" {
  type = object({ bronze = string, silver = string, gold = string, explorer = string, deploy = string })
}
variable "deploy_principal_arns" {
  description = "Existing identities used from the operator PC. No access keys are created."
  type        = set(string)
  validation {
    condition     = length(var.deploy_principal_arns) > 0 && alltrue([for arn in var.deploy_principal_arns : can(regex("^arn:aws:iam::[0-9]{12}:(role|user)/.+$", arn)) && !strcontains(arn, "*")])
    error_message = "Name explicit existing IAM roles/users; account root and wildcard trust are not allowed."
  }
}
provider "aws" {
  region              = var.region
  profile             = var.profile
  allowed_account_ids = [var.account_id]
}
resource "aws_iam_openid_connect_provider" "cluster" {
  url            = var.issuer_url
  client_id_list = ["sts.amazonaws.com"]
}
locals { issuer = trimprefix(var.issuer_url, "https://") }
resource "aws_iam_role" "workload" {
  for_each = var.service_accounts
  name     = "${var.name}-${each.key}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow", Action = "sts:AssumeRoleWithWebIdentity"
      Principal = { Federated = aws_iam_openid_connect_provider.cluster.arn }
      Condition = { StringEquals = {
        "${local.issuer}:aud" = "sts.amazonaws.com"
        "${local.issuer}:sub" = "system:serviceaccount:${var.namespace}:${each.value}"
      } }
    }]
  })
}
resource "aws_iam_role_policy_attachment" "workload" {
  for_each   = var.service_accounts
  role       = aws_iam_role.workload[each.key].name
  policy_arn = var.policy_arns[each.key]
}
resource "aws_iam_role" "deploy" {
  name = "${var.name}-deploy"
  assume_role_policy = jsonencode({
    Version   = "2012-10-17"
    Statement = [{ Effect = "Allow", Action = "sts:AssumeRole", Principal = { AWS = sort(tolist(var.deploy_principal_arns)) } }]
  })
}
resource "aws_iam_role_policy_attachment" "deploy" {
  role       = aws_iam_role.deploy.name
  policy_arn = var.policy_arns.deploy
}
output "workload_roles" {
  value = { for name, role in aws_iam_role.workload : name => {
    arn      = role.arn, namespace = var.namespace, service_account = var.service_accounts[name],
    audience = "sts.amazonaws.com", issuer = var.issuer_url
  } }
}
output "deploy_role_arn" { value = aws_iam_role.deploy.arn }
