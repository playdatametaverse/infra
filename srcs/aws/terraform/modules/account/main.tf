terraform {
  required_version = ">= 1.11, < 2.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}
variable "name" { type = string }
variable "display_name" {
  description = "Optional Name-tag prefix, separate from immutable resource names."
  type        = string
  default     = null
}
variable "account_key" { type = string }
variable "vpc_cidr" { type = string }
variable "az_id" { type = string }
variable "ami_id" { type = string }
variable "egress" { type = string }
variable "key_name" { type = string }
variable "public_key" { type = string }
variable "ssh_port" { type = number }
variable "cpu_credits" { type = string }
variable "instance_profiles" {
  type    = map(string)
  default = {}
}
variable "nodes" {
  type = map(object({
    role          = string
    instance_type = string
    root_gib      = number
    public_ip     = bool
  }))
}
variable "s3_bucket_arn" {
  type    = string
  default = null
}
variable "enable_s3_endpoint" {
  type    = bool
  default = false
}
locals {
  display_name = coalesce(var.display_name, var.name)
}
module "network" {
  source         = "../network"
  name           = local.display_name
  cidr           = var.vpc_cidr
  az_ids         = { primary = var.az_id }
  public_subnets = true
  egress         = var.egress
}
module "groups" {
  source       = "../security-groups"
  name         = var.name
  display_name = local.display_name
  vpc_id       = module.network.vpc_id
  roles        = toset([for n in var.nodes : n.role])
}
module "compute" {
  source            = "../compute"
  name              = local.display_name
  ami_id            = var.ami_id
  key_name          = var.key_name
  public_key        = var.public_key
  ssh_port          = var.ssh_port
  cpu_credits       = var.cpu_credits
  instance_profiles = var.instance_profiles
  subnet_ids        = module.network.subnet_ids
  sg_ids            = module.groups.ids
  nodes = { for name, n in var.nodes : name => merge(n, {
    account     = var.account_key, az = "primary",
    subnet_tier = n.public_ip ? "public" : "private", data_disks = {}
  }) }
}
data "aws_region" "current" {}
resource "aws_vpc_endpoint" "s3" {
  count             = var.enable_s3_endpoint ? 1 : 0
  vpc_id            = module.network.vpc_id
  service_name      = "com.amazonaws.${data.aws_region.current.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = values(module.network.route_table_ids)
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow", Principal = "*", Action = ["s3:GetBucketLocation", "s3:ListBucket", "s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:AbortMultipartUpload", "s3:ListMultipartUploadParts"]
        Resource = [var.s3_bucket_arn, "${var.s3_bucket_arn}/*"]
      },
      {
        # registry.k8s.io redirects AWS image pulls to this regional public bucket.
        Sid       = "ReadKubernetesImages"
        Effect    = "Allow"
        Principal = "*"
        Action    = ["s3:GetObject"]
        Resource  = ["arn:aws:s3:::prod-registry-k8s-io-${data.aws_region.current.region}/containers/images/*"]
      }
    ]
  })
  tags = { Name = "${local.display_name}-s3" }
}
output "vpc_id" { value = module.network.vpc_id }
output "subnet_ids" { value = module.network.subnet_ids }
output "subnet_cidrs" { value = module.network.subnet_cidrs }
output "route_table_ids" { value = module.network.route_table_ids }
output "groups" { value = module.groups.ids }
output "instances" { value = module.compute.instances }
output "s3_prefix_list_id" { value = try(aws_vpc_endpoint.s3[0].prefix_list_id, null) }
output "nat_gateway_ids" { value = module.network.nat_gateway_ids }
