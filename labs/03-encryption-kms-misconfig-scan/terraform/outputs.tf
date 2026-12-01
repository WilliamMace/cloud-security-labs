output "kms_key_alias" {
  value       = aws_kms_alias.lab.name
  description = "Alias of the lab customer-managed key."
}

output "data_bucket" {
  value       = aws_s3_bucket.data.id
  description = "Encrypted sandbox data bucket."
}

output "config_bucket" {
  value       = try(aws_s3_bucket.config[0].id, "not-managed")
  description = "Config delivery bucket, if this lab manages the recorder."
}
