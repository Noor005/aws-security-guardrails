terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region  = "us-east-2"
  profile = "security-lab"

  default_tags {
    tags = {
      Project   = "CloudSecurityGuardrails"
      ManagedBy = "Terraform"
    }
  }
}

resource "aws_s3_bucket" "environment" {
  for_each = toset(["development", "production"])

  bucket_prefix = "security-guardrails-${each.key}-"

  tags = {
    Environment = each.key
  }
}

resource "aws_s3_bucket_public_access_block" "environment" {
  for_each = aws_s3_bucket.environment

  bucket = each.value.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "environment" {
  for_each = aws_s3_bucket.environment

  bucket = each.value.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

output "environment_buckets" {
  value = {
    for name, bucket in aws_s3_bucket.environment :
    name => bucket.id
  }
}
