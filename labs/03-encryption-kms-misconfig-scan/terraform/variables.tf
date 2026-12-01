variable "aws_region" {
  type        = string
  default     = "us-east-1"
  description = "Region for the CMK, buckets, and Config resources."
}

variable "name_prefix" {
  type        = string
  default     = "lab-enc03"

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name_prefix))
    error_message = "name_prefix must be lowercase letters, numbers, or hyphens."
  }
}

variable "manage_config_recorder" {
  type        = bool
  default     = true
  description = "If false, this template will not create or overwrite the account Config recorder and delivery channel. Set false if Config is already managed."
}

variable "enable_bucket_force_destroy" {
  type        = bool
  default     = false
  description = "Allow terraform destroy to delete objects in the lab buckets."
}
