provider "aws" {
  alias               = "account1"
  region              = var.region
  profile             = var.accounts["account-1"].profile
  allowed_account_ids = [var.accounts["account-1"].id]
  default_tags { tags = { Project = var.name, ManagedBy = "terraform" } }
}

provider "aws" {
  alias               = "account2"
  region              = var.region
  profile             = var.accounts["account-2"].profile
  allowed_account_ids = [var.accounts["account-2"].id]
  default_tags { tags = { Project = var.name, ManagedBy = "terraform" } }
}

provider "aws" {
  alias               = "account3"
  region              = var.region
  profile             = var.accounts["account-3"].profile
  allowed_account_ids = [var.accounts["account-3"].id]
  default_tags { tags = { Project = var.name, ManagedBy = "terraform" } }
}

provider "aws" {
  alias               = "account4"
  region              = var.region
  profile             = var.accounts["account-4"].profile
  allowed_account_ids = [var.accounts["account-4"].id]
  default_tags { tags = { Project = var.name, ManagedBy = "terraform" } }
}

provider "aws" {
  alias               = "account5"
  region              = var.region
  profile             = var.accounts["account-5"].profile
  allowed_account_ids = [var.accounts["account-5"].id]
  default_tags { tags = { Project = var.name, ManagedBy = "terraform" } }
}
