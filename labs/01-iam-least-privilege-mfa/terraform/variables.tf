variable "aws_region" {
  description = "AWS region for IAM (IAM is global, but the provider still needs a region)."
  type        = string
  default     = "us-east-1"
}

variable "name_prefix" {
  description = "Prefix for IAM names. Change this so lab resources are obvious and unique in your account."
  type        = string
  default     = "lab-iam01"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name_prefix))
    error_message = "name_prefix must be lowercase letters, numbers, or hyphens."
  }
}

variable "password_min_length" {
  description = "Minimum IAM user password length (IA-5)."
  type        = number
  default     = 14
}

variable "password_max_age_days" {
  description = "Maximum password age in days. Set to 0 in terraform.tfvars if you do not want expiry in a short-lived lab."
  type        = number
  default     = 90
}

variable "password_reuse_prevention" {
  description = "Number of previous passwords that may not be reused."
  type        = number
  default     = 24
}

variable "operator_bucket_arn" {
  description = "Optional S3 bucket ARN the operator role may read. Leave the default to skip S3 object access, or set a sandbox bucket you own."
  type        = string
  default     = ""
}
