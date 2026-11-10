module "account1" {
  source             = "../../modules/account"
  providers          = { aws = aws.account1 }
  name               = "${var.name}-account-1"
  display_name       = "${var.name}1"
  account_key        = "account-1"
  vpc_cidr           = var.accounts["account-1"].vpc_cidr
  az_id              = var.az_id
  ami_id             = var.ami_id
  egress             = "none"
  key_name           = "${var.name}-account-1"
  public_key         = var.public_key
  ssh_port           = var.ports.ssh
  cpu_credits        = var.cpu_credits
  nodes              = local.node_specs["account-1"]
  enable_s3_endpoint = false
  s3_bucket_arn      = null
}

module "account2" {
  source             = "../../modules/account"
  providers          = { aws = aws.account2 }
  name               = "${var.name}-account-2"
  display_name       = "${var.name}2"
  account_key        = "account-2"
  vpc_cidr           = var.accounts["account-2"].vpc_cidr
  az_id              = var.az_id
  ami_id             = var.ami_id
  egress             = "nat"
  key_name           = "${var.name}-account-2"
  public_key         = var.public_key
  ssh_port           = var.ports.ssh
  cpu_credits        = var.cpu_credits
  nodes              = local.node_specs["account-2"]
  instance_profiles  = var.enable_autoscaler ? { control = aws_iam_instance_profile.autoscaler[0].name } : {}
  enable_s3_endpoint = true
  s3_bucket_arn      = module.data_lake.bucket_arn
}

module "account3" {
  source             = "../../modules/account"
  providers          = { aws = aws.account3 }
  name               = "${var.name}-account-3"
  display_name       = "${var.name}3"
  account_key        = "account-3"
  vpc_cidr           = var.accounts["account-3"].vpc_cidr
  az_id              = var.az_id
  ami_id             = var.ami_id
  egress             = "nat"
  key_name           = "${var.name}-account-3"
  public_key         = var.public_key
  ssh_port           = var.ports.ssh
  cpu_credits        = var.cpu_credits
  nodes              = local.node_specs["account-3"]
  enable_s3_endpoint = true
  s3_bucket_arn      = module.data_lake.bucket_arn
}

module "account4" {
  source             = "../../modules/account"
  providers          = { aws = aws.account4 }
  name               = "${var.name}-account-4"
  display_name       = "${var.name}4"
  account_key        = "account-4"
  vpc_cidr           = var.accounts["account-4"].vpc_cidr
  az_id              = var.az_id
  ami_id             = var.ami_id
  egress             = "nat"
  key_name           = "${var.name}-account-4"
  public_key         = var.public_key
  ssh_port           = var.ports.ssh
  cpu_credits        = var.cpu_credits
  nodes              = local.node_specs["account-4"]
  enable_s3_endpoint = true
  s3_bucket_arn      = module.data_lake.bucket_arn
}

module "account5" {
  source             = "../../modules/account"
  providers          = { aws = aws.account5 }
  name               = "${var.name}-account-5"
  display_name       = "${var.name}5"
  account_key        = "account-5"
  vpc_cidr           = var.accounts["account-5"].vpc_cidr
  az_id              = var.az_id
  ami_id             = var.ami_id
  egress             = "nat"
  key_name           = "${var.name}-account-5"
  public_key         = var.public_key
  ssh_port           = var.ports.ssh
  cpu_credits        = var.cpu_credits
  nodes              = local.node_specs["account-5"]
  enable_s3_endpoint = true
  s3_bucket_arn      = module.data_lake.bucket_arn
}
