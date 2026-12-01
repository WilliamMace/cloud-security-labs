variable "aws_region" {
  description = "Primary region for the log bucket, GuardDuty detector, and CloudWatch resources."
  type        = string
  default     = "us-east-1"
}

variable "name_prefix" {
  description = "Lowercase prefix used in resource names. S3 bucket names must be globally unique."
  type        = string
  default     = "lab-log02"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name_prefix))
    error_message = "name_prefix must be lowercase letters, numbers, or hyphens."
  }
}

variable "alarm_email" {
  description = "Email address for SNS alarm notifications. You must confirm the subscription."
  type        = string
}

variable "enable_guardduty" {
  description = "Set to false if you already have GuardDuty enabled and do not want this lab to manage it."
  type        = bool
  default     = true
}

variable "enable_bucket_force_destroy" {
  description = "If true, terraform destroy will delete log objects. Default false to avoid accidental log loss."
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "CloudWatch log group retention in days (hot logs). The sample SSP discusses a 90-day policy."
  type        = number
  default     = 90
}
