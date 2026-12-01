output "cloudtrail_name" {
  value       = aws_cloudtrail.management.name
  description = "Name of the management-event trail."
}

output "log_bucket" {
  value       = aws_s3_bucket.trail.id
  description = "Log archive bucket name."
}

output "log_group" {
  value       = aws_cloudwatch_log_group.trail.name
  description = "CloudWatch log group for the trail."
}

output "sns_topic_arn" {
  value       = aws_sns_topic.alarms.arn
  description = "SNS topic for lab alarms. Confirm the email subscription."
}

output "guardduty_detector_id" {
  value       = try(aws_guardduty_detector.lab[0].id, "not-managed")
  description = "GuardDuty detector ID, or not-managed if enable_guardduty is false."
}
