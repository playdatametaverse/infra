variable "name" {
  type = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,29}$", var.name))
    error_message = "Use a unique project prefix of 3..30 lowercase characters."
  }
}
variable "region" {
  type    = string
  default = "ap-northeast-2"
  validation {
    condition     = var.region == "ap-northeast-2"
    error_message = "This deployment is configured for Seoul."
  }
}
variable "accounts" {
  type = map(object({ id = string, profile = string, vpc_cidr = string }))
  validation {
    condition     = toset(keys(var.accounts)) == toset(["account-1", "account-2", "account-3", "account-4", "account-5"]) && length(distinct([for a in values(var.accounts) : a.id])) == 5
    error_message = "Provide exactly five different account IDs mapped to account-1..account-5."
  }
  validation {
    condition     = alltrue([for a in values(var.accounts) : can(regex("^[0-9]{12}$", a.id)) && length(trimspace(a.profile)) > 0 && can(cidrnetmask(a.vpc_cidr)) && endswith(a.vpc_cidr, "/16")])
    error_message = "Each account needs a 12-digit ID, local CLI profile and confirmed IPv4 /16 VPC CIDR."
  }
  validation {
    condition     = length(distinct([for a in values(var.accounts) : try(cidrhost(a.vpc_cidr, 0), "")])) == 5
    error_message = "Account VPC CIDRs must not overlap."
  }
}
variable "az_id" {
  type = string
  validation {
    condition     = can(regex("^apne2-az[0-9]+$", var.az_id))
    error_message = "Use one confirmed Seoul AZ ID common to all accounts, not an account-specific AZ name."
  }
}
variable "ami_id" { type = string }
variable "public_key" { type = string }
variable "root_volume_gib" {
  type    = object({ nginx = number, bastion = number, control = number, worker = number })
  default = { nginx = 20, bastion = 20, control = 40, worker = 50 }
  validation {
    condition     = alltrue([for size in values(var.root_volume_gib) : size >= 20 && floor(size) == size])
    error_message = "Specify each root volume explicitly, at least 20 GiB."
  }
}
variable "cpu_credits" {
  type    = string
  default = "standard"
  validation {
    condition     = var.cpu_credits == "standard"
    error_message = "Unlimited is prohibited: CPU-credit surplus charges must not occur."
  }
}
variable "admin_cidrs" {
  type = set(string)
  validation {
    condition     = length(var.admin_cidrs) > 0 && alltrue([for c in var.admin_cidrs : can(cidrnetmask(c)) && !endswith(c, "/0")])
    error_message = "Supply explicit administrator IPv4 CIDRs; public SSH to everyone is not allowed."
  }
}
variable "web_client_cidrs" {
  description = "Allowed service clients: HTTP in the SG and HTTPS application paths in subsequent Nginx configuration. OIDC documents remain publicly reachable over HTTPS."
  type        = set(string)
  validation {
    condition     = length(var.web_client_cidrs) > 0 && alltrue([for c in var.web_client_cidrs : can(cidrnetmask(c)) && endswith(c, "/32")])
    error_message = "Supply explicit web client IPv4 /32 addresses; unrestricted service access is not allowed."
  }
}
variable "home_public_cidrs" {
  type = set(string)
  validation {
    condition     = length(var.home_public_cidrs) > 0 && alltrue([for c in var.home_public_cidrs : can(cidrnetmask(c)) && !endswith(c, "/0")])
    error_message = "Supply the home network public IPv4 CIDRs for WireGuard."
  }
}
variable "data_bucket_name" { type = string }
variable "kafka_proxy_ports" {
  description = "Broker-specific TCP listeners on the bastion private IP. Match Ansible kafka_proxy_brokers."
  type        = map(number)
  default     = { "201" = 19092, "202" = 19093, "203" = 19094 }
  validation {
    condition = (
      toset(keys(var.kafka_proxy_ports)) == toset(["201", "202", "203"]) &&
      length(distinct(values(var.kafka_proxy_ports))) == 3 &&
      alltrue([for p in values(var.kafka_proxy_ports) : p >= 1024 && p <= 65535 && floor(p) == p && !contains(values(var.ports), p)])
    )
    error_message = "Specify three distinct non-reserved integer TCP ports for brokers 201, 202 and 203."
  }
}
variable "generation" { type = string }
variable "release" { type = string }
variable "enable_autoscaler" {
  description = "Prepare launch templates and controller IAM only; does not start the scaler or create extra EC2 instances."
  type        = bool
  default     = false
}
variable "autoscaler_ssh_public_key" {
  description = "Dedicated controller SSH public key. Never put a private key in Terraform."
  type        = string
  default     = ""
  validation {
    condition     = !var.enable_autoscaler || can(regex("^ssh-ed25519 [A-Za-z0-9+/=]+( .*)?$", trimspace(var.autoscaler_ssh_public_key)))
    error_message = "Enabling autoscaler preparation requires a dedicated ssh-ed25519 public key."
  }
}
variable "ports" {
  description = "Project +5 convention; HTTP/HTTPS unchanged. Ansible must use these same values."
  type        = object({ ssh = number, api = number, kubelet = number, vxlan = number, wireguard = number, node_exporter = number })
  default     = { ssh = 27, api = 6448, kubelet = 10255, vxlan = 4794, wireguard = 51825, node_exporter = 9105 }
  validation {
    condition     = alltrue([for p in values(var.ports) : p >= 1 && p <= 65535 && floor(p) == p])
    error_message = "All configured service ports must be valid integer ports."
  }
}
