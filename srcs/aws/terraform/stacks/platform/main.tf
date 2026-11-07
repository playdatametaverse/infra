terraform {
  required_version = ">= 1.11, < 2.0"
  backend "s3" {}
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}
locals {
  node_specs = {
    account-1 = {
      nginx   = { role = "nginx", instance_type = "t3.medium", root_gib = var.root_volume_gib.nginx, public_ip = true }
      bastion = { role = "bastion", instance_type = "t3.small", root_gib = var.root_volume_gib.bastion, public_ip = true }
    }
    account-2 = {
      control = { role = "control", instance_type = "t3.2xlarge", root_gib = var.root_volume_gib.control, public_ip = false }
    }
    account-3 = {
      worker-1 = { role = "worker", instance_type = "t3.large", root_gib = var.root_volume_gib.worker, public_ip = false }
    }
    account-4 = {
      worker-2 = { role = "worker", instance_type = "t3.large", root_gib = var.root_volume_gib.worker, public_ip = false }
    }
    account-5 = {
      worker-3 = { role = "worker", instance_type = "t3.large", root_gib = var.root_volume_gib.worker, public_ip = false }
    }
  }
}
module "data_lake" {
  source      = "../../modules/data-lake"
  providers   = { aws = aws.account1 }
  name        = var.name
  bucket_name = var.data_bucket_name
  generation  = var.generation
  release     = var.release
}
