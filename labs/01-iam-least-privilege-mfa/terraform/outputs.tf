output "security_readonly_group" {
  description = "Name of the SecurityReadOnly group."
  value       = aws_iam_group.security_readonly.name
}

output "app_operator_group" {
  description = "Name of the AppOperator group."
  value       = aws_iam_group.app_operator.name
}

output "break_glass_group" {
  description = "Name of the BreakGlass group. Use rarely; require MFA on members."
  value       = aws_iam_group.break_glass.name
}

output "require_mfa_policy_arn" {
  description = "ARN of the MFA enforcement policy."
  value       = aws_iam_policy.require_mfa.arn
}

output "operator_role_arn" {
  description = "ARN of the MFA-gated operator role."
  value       = aws_iam_role.operator.arn
}

output "reminder" {
  description = "Operational reminder; not a secret."
  value       = "Template only. Create test users manually, enroll MFA, and do not create long-lived access keys."
}
