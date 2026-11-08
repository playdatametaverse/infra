variable "name" {
  type    = string
  default = "metaverse"
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.name))
    error_message = "Use a short lowercase project prefix."
  }
}
variable "region" {
  type    = string
  default = "ap-northeast-2"
  validation {
    condition     = var.region == "ap-northeast-2"
    error_message = "This stack reuses the Seoul platform."
  }
}
variable "accounts" {
  type = object({ account1 = object({ id = string, profile = string }), account2 = object({ id = string, profile = string }) })
  default = {
    account1 = { id = "541308265856", profile = "account-1" }
    account2 = { id = "529088287882", profile = "account-2" }
  }
}
variable "platform_state" {
  type    = object({ bucket = string, key = string })
  default = { bucket = "metaverse-tfstate-541308265856-ap-northeast-2-an", key = "metaverse/platform.tfstate" }
}
variable "az_id" {
  type    = string
  default = "apne2-az1"
}
variable "subnet_cidrs" {
  type    = object({ account1 = string, account2 = string })
  default = { account1 = "10.81.20.0/24", account2 = "10.82.20.0/24" }
  validation {
    condition     = alltrue([for c in values(var.subnet_cidrs) : can(cidrnetmask(c)) && endswith(c, "/24")])
    error_message = "Provide two unused /24 IPv4 subnet CIDRs inside their respective existing VPCs."
  }
}
variable "ami_id" { type = string }
variable "public_key" { type = string }
