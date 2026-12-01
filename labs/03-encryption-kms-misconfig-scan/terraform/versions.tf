# Template only — not applied in this repository.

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
      Lab         = "03-encryption-kms-misconfig-scan"
      Environment = "personal-sandbox"
      ManagedBy   = "terraform-template"
    }
  }
}
