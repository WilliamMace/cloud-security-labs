# Template only — not applied in this repository.
# Pin a recent AWS provider. Adjust if your personal environment requires it.

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "cloud-security-labs"
      Lab         = "01-iam-least-privilege-mfa"
      Environment = "personal-sandbox"
      ManagedBy   = "terraform-template"
    }
  }
}
