mock_provider "aws" {
  mock_resource "aws_iam_openid_connect_provider" {
    defaults = { arn = "arn:aws:iam::111111111111:oidc-provider/auth.example.com/k8s-oidc" }
  }
}
variables {
  name             = "metaverse-test"
  region           = "ap-northeast-2"
  profile          = "fixture-account-1"
  account_id       = "111111111111"
  issuer_url       = "https://auth.example.com/k8s-oidc"
  namespace        = "pipeline"
  service_accounts = { bronze = "spark-bronze", silver = "spark-silver", gold = "spark-gold", explorer = "explorer" }
  policy_arns = {
    bronze   = "arn:aws:iam::111111111111:policy/test-bronze"
    silver   = "arn:aws:iam::111111111111:policy/test-silver"
    gold     = "arn:aws:iam::111111111111:policy/test-gold"
    explorer = "arn:aws:iam::111111111111:policy/test-explorer"
    deploy   = "arn:aws:iam::111111111111:policy/test-deploy"
  }
  deploy_principal_arns = ["arn:aws:iam::111111111111:role/ExistingOperator"]
}
run "identity_boundary" {
  command = apply
  assert {
    condition     = alltrue([for key, role in aws_iam_role.workload : jsondecode(role.assume_role_policy).Statement[0].Condition.StringEquals["auth.example.com/k8s-oidc:sub"] == "system:serviceaccount:pipeline:${var.service_accounts[key]}" && jsondecode(role.assume_role_policy).Statement[0].Condition.StringEquals["auth.example.com/k8s-oidc:aud"] == "sts.amazonaws.com"])
    error_message = "Every workload trust must pin both the exact service account subject and STS audience."
  }
  assert {
    condition     = !strcontains(aws_iam_role.deploy.assume_role_policy, "ec2.amazonaws.com") && !strcontains(aws_iam_role.deploy.assume_role_policy, ":root")
    error_message = "PC release uploads must trust named operators, not every EC2 or account root."
  }
}
run "reject_wildcard_subject" {
  command = plan
  variables { namespace = "*" }
  expect_failures = [var.namespace]
}
run "reject_http_issuer" {
  command = plan
  variables { issuer_url = "http://auth.example.com/k8s-oidc" }
  expect_failures = [var.issuer_url]
}
