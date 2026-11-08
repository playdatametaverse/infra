module "peering_1_2" {
  source    = "../../modules/peering"
  providers = { aws.requester = aws.account1, aws.accepter = aws.account2 }
  name      = "${var.name}-1-2"
  requester = local.account_links["account-1"]
  accepter  = local.account_links["account-2"]
}

module "peering_1_3" {
  source    = "../../modules/peering"
  providers = { aws.requester = aws.account1, aws.accepter = aws.account3 }
  name      = "${var.name}-1-3"
  requester = local.account_links["account-1"]
  accepter  = local.account_links["account-3"]
}

module "peering_1_4" {
  source    = "../../modules/peering"
  providers = { aws.requester = aws.account1, aws.accepter = aws.account4 }
  name      = "${var.name}-1-4"
  requester = local.account_links["account-1"]
  accepter  = local.account_links["account-4"]
}

module "peering_1_5" {
  source    = "../../modules/peering"
  providers = { aws.requester = aws.account1, aws.accepter = aws.account5 }
  name      = "${var.name}-1-5"
  requester = local.account_links["account-1"]
  accepter  = local.account_links["account-5"]
}

module "peering_2_3" {
  source    = "../../modules/peering"
  providers = { aws.requester = aws.account2, aws.accepter = aws.account3 }
  name      = "${var.name}-2-3"
  requester = local.account_links["account-2"]
  accepter  = local.account_links["account-3"]
}

module "peering_2_4" {
  source    = "../../modules/peering"
  providers = { aws.requester = aws.account2, aws.accepter = aws.account4 }
  name      = "${var.name}-2-4"
  requester = local.account_links["account-2"]
  accepter  = local.account_links["account-4"]
}

module "peering_2_5" {
  source    = "../../modules/peering"
  providers = { aws.requester = aws.account2, aws.accepter = aws.account5 }
  name      = "${var.name}-2-5"
  requester = local.account_links["account-2"]
  accepter  = local.account_links["account-5"]
}

module "peering_3_4" {
  source    = "../../modules/peering"
  providers = { aws.requester = aws.account3, aws.accepter = aws.account4 }
  name      = "${var.name}-3-4"
  requester = local.account_links["account-3"]
  accepter  = local.account_links["account-4"]
}

module "peering_3_5" {
  source    = "../../modules/peering"
  providers = { aws.requester = aws.account3, aws.accepter = aws.account5 }
  name      = "${var.name}-3-5"
  requester = local.account_links["account-3"]
  accepter  = local.account_links["account-5"]
}

module "peering_4_5" {
  source    = "../../modules/peering"
  providers = { aws.requester = aws.account4, aws.accepter = aws.account5 }
  name      = "${var.name}-4-5"
  requester = local.account_links["account-4"]
  accepter  = local.account_links["account-5"]
}
