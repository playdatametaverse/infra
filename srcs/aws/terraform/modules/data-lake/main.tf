terraform {
  required_version = ">= 1.11, < 2.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 6.68" }
  }
}

variable "name" { type = string }
variable "bucket_name" {
  type = string
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "Use a globally unique, lowercase S3 bucket name (3..63 characters)."
  }
}
variable "pipeline_prefix" {
  type    = string
  default = "pipeline"
  validation {
    condition     = can(regex("^[A-Za-z0-9_-]+(/[A-Za-z0-9_-]+)*$", var.pipeline_prefix))
    error_message = "Use explicit path components without wildcards or traversal."
  }
}
variable "generation" {
  type = string
  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9._-]{0,79}$", var.generation))
    error_message = "generation must match the application's explicit generation name."
  }
}
variable "release" {
  type = string
  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9._-]{0,79}$", var.release))
    error_message = "release must be one explicit path component without wildcards."
  }
}

resource "aws_s3_bucket" "this" {
  bucket        = var.bucket_name
  force_destroy = false
  tags          = { Name = var.name, Purpose = "spark-data-and-releases" }
}
resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = aws_s3_bucket.this.id
  rule { object_ownership = "BucketOwnerEnforced" }
}
resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}
resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration { status = "Enabled" }
}
resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "DenyInsecureTransport", Effect = "Deny", Principal = "*", Action = "s3:*"
      Resource  = [aws_s3_bucket.this.arn, "${aws_s3_bucket.this.arn}/*"]
      Condition = { Bool = { "aws:SecureTransport" = "false", "aws:PrincipalIsAWSService" = "false" } }
    }]
  })
}

locals {
  tables      = "${var.pipeline_prefix}/tables/${var.generation}"
  checkpoints = "${var.pipeline_prefix}/checkpoints/${var.generation}"
  state       = "${var.pipeline_prefix}/state/${var.generation}"
  apps        = "apps/${var.release}"
  # Paths follow feat/15 c0d9d3f Step2 Settings.table/checkpoint/state and jobs.py.
  access = {
    bronze = {
      read  = [local.apps]
      write = ["${local.tables}/bronze", "${local.checkpoints}/bronze", "${local.state}/bronze-identity"]
    }
    silver = {
      read  = [local.apps, "${local.tables}/bronze"]
      write = ["${local.tables}/silver", "${local.tables}/error", "${local.checkpoints}/silver", "${local.state}/silver-identity"]
    }
    gold = {
      read  = [local.apps, "${local.tables}/silver"]
      write = ["${local.tables}/gold", "${local.checkpoints}/gold", "${local.state}/gold-identity", "${local.state}/gold-batches"]
    }
    explorer = {
      read  = ["${local.tables}/bronze", "${local.tables}/silver", "${local.tables}/gold", "${local.state}/gold-batches"]
      write = []
    }
    deploy = {
      read  = []
      write = [local.apps]
    }
  }
  policy_documents = { for role, paths in local.access : role => {
    Version = "2012-10-17"
    Statement = concat([
      {
        Sid      = "BucketLocation", Effect = "Allow", Action = ["s3:GetBucketLocation"]
        Resource = [aws_s3_bucket.this.arn]
      },
      {
        Sid       = "ListAllowedPrefixes", Effect = "Allow", Action = ["s3:ListBucket"]
        Resource  = [aws_s3_bucket.this.arn]
        Condition = { StringLike = { "s3:prefix" = flatten([for p in distinct(concat(paths.read, paths.write)) : [p, "${p}/*"]]) } }
      },
      {
        Sid      = "ReadAllowedObjects", Effect = "Allow", Action = ["s3:GetObject"]
        Resource = flatten([for p in distinct(concat(paths.read, paths.write)) : ["${aws_s3_bucket.this.arn}/${p}", "${aws_s3_bucket.this.arn}/${p}/*"]])
      }
      ], length(paths.write) == 0 ? [] : [
      {
        Sid      = "WriteOwnedObjects", Effect = "Allow"
        Action   = concat(["s3:PutObject", "s3:AbortMultipartUpload", "s3:ListMultipartUploadParts"], role == "deploy" ? [] : ["s3:DeleteObject"])
        Resource = flatten([for p in paths.write : ["${aws_s3_bucket.this.arn}/${p}", "${aws_s3_bucket.this.arn}/${p}/*"]])
      }
    ])
  } }
}
resource "aws_iam_policy" "access" {
  for_each    = local.policy_documents
  name        = "${var.name}-s3-${each.key}"
  description = "Explicit ${each.key} paths for generation ${var.generation}; no bucket administration."
  policy      = jsonencode(each.value)
}
output "bucket_name" { value = aws_s3_bucket.this.id }
output "bucket_arn" { value = aws_s3_bucket.this.arn }
output "policy_arns" { value = { for role, policy in aws_iam_policy.access : role => policy.arn } }
output "access_paths" { value = local.access }
output "policy_json" { value = { for role, policy in aws_iam_policy.access : role => policy.policy } }
