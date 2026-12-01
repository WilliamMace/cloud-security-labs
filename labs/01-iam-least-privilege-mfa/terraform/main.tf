# -----------------------------------------------------------------------------
# Lab 1 template: IAM least privilege + MFA
# NOT EXECUTED in this repository. Review before any apply in a personal account.
# WARNING: An MFA-deny policy can lock you out if attached to your only admin user.
# -----------------------------------------------------------------------------

data "aws_caller_identity" "current" {}

# IA-5 / AC-7 — account password policy. This is account-wide. Confirm you are
# in a personal sandbox before applying; it will change the account's IAM user
# password policy.
resource "aws_iam_account_password_policy" "lab" {
  minimum_password_length        = var.password_min_length
  require_lowercase_characters   = true
  require_uppercase_characters   = true
  require_numbers                = true
  require_symbols                = true
  allow_users_to_change_password = true
  hard_expiry                    = false
  max_password_age               = var.password_max_age_days
  password_reuse_prevention      = var.password_reuse_prevention
}

# AC-2 — job-function groups. Add users you create manually.
resource "aws_iam_group" "security_readonly" {
  name = "${var.name_prefix}-security-readonly"
}

resource "aws_iam_group" "app_operator" {
  name = "${var.name_prefix}-app-operator"
}

resource "aws_iam_group" "break_glass" {
  name = "${var.name_prefix}-break-glass"
}

# Security readers get AWS-managed SecurityAudit and ViewOnly (least privilege
# relative to an administrator). Still more than a typical ISSO needs day to day;
# scope down if you use this beyond a lab.
resource "aws_iam_group_policy_attachment" "security_audit" {
  group      = aws_iam_group.security_readonly.name
  policy_arn = "arn:aws:iam::aws:policy/SecurityAudit"
}

resource "aws_iam_group_policy_attachment" "security_viewonly" {
  group      = aws_iam_group.security_readonly.name
  policy_arn = "arn:aws:iam::aws:policy/job-function/ViewOnlyAccess"
}

# IA-2 / AC-17 — deny most actions unless MFA is present.
# NotAction leaves only the minimum needed to set up MFA and change a password
# so a new user can enroll. Adjust carefully.
data "aws_iam_policy_document" "require_mfa" {
  statement {
    sid    = "AllowViewAccountInfo"
    effect = "Allow"
    actions = [
      "iam:GetAccountPasswordPolicy",
      "iam:ListVirtualMFADevices",
      "iam:ListUsers",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "AllowManageOwnPasswordsAndMFA"
    effect = "Allow"
    actions = [
      "iam:ChangePassword",
      "iam:GetUser",
      "iam:CreateVirtualMFADevice",
      "iam:DeleteVirtualMFADevice",
      "iam:EnableMFADevice",
      "iam:DeactivateMFADevice",
      "iam:ListMFADevices",
      "iam:ResyncMFADevice",
    ]
    resources = [
      "arn:aws:iam::${data.aws_caller_identity.current.account_id}:user/$${aws:username}",
      "arn:aws:iam::${data.aws_caller_identity.current.account_id}:mfa/$${aws:username}",
    ]
  }

  statement {
    sid    = "DenyAllExceptListedIfNoMFA"
    effect = "Deny"
    not_actions = [
      "iam:CreateVirtualMFADevice",
      "iam:EnableMFADevice",
      "iam:GetUser",
      "iam:ListMFADevices",
      "iam:ListVirtualMFADevices",
      "iam:ResyncMFADevice",
      "iam:ChangePassword",
      "iam:GetAccountPasswordPolicy",
      "sts:GetSessionToken",
    ]
    resources = ["*"]

    condition {
      test     = "BoolIfExists"
      variable = "aws:MultiFactorAuthPresent"
      values   = ["false"]
    }
  }
}

resource "aws_iam_policy" "require_mfa" {
  name        = "${var.name_prefix}-require-mfa"
  description = "Lab policy: deny most actions when MFA is not present."
  policy      = data.aws_iam_policy_document.require_mfa.json
}

resource "aws_iam_group_policy_attachment" "operator_mfa" {
  group      = aws_iam_group.app_operator.name
  policy_arn = aws_iam_policy.require_mfa.arn
}

resource "aws_iam_group_policy_attachment" "readonly_mfa" {
  group      = aws_iam_group.security_readonly.name
  policy_arn = aws_iam_policy.require_mfa.arn
}

# Break-glass also gets the MFA policy in the intended end state (see sample
# POA&M ARP-POAM-001). Do not create a long-lived access key for this group.
resource "aws_iam_group_policy_attachment" "break_glass_mfa" {
  group      = aws_iam_group.break_glass.name
  policy_arn = aws_iam_policy.require_mfa.arn
}

# AC-6 — permission boundary caps operator maximum privilege.
data "aws_iam_policy_document" "operator_boundary" {
  statement {
    sid       = "MaxPrivilegeForLabOperators"
    effect    = "Allow"
    actions   = [
      "ec2:Describe*",
      "ec2:StartInstances",
      "ec2:StopInstances",
      "cloudwatch:Describe*",
      "cloudwatch:Get*",
      "cloudwatch:List*",
      "logs:Describe*",
      "logs:Get*",
      "logs:List*",
      "logs:FilterLogEvents",
      "s3:ListAllMyBuckets",
      "s3:ListBucket",
      "s3:GetObject",
      "sts:AssumeRole",
    ]
    resources = ["*"]
  }

  statement {
    sid     = "DenyIamAndKeyAdmin"
    effect  = "Deny"
    actions = [
      "iam:*",
      "kms:ScheduleKeyDeletion",
      "kms:DisableKey",
      "kms:PutKeyPolicy",
      "account:*",
      "organizations:*",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "operator_boundary" {
  name        = "${var.name_prefix}-operator-boundary"
  description = "Lab permission boundary for app operators."
  policy      = data.aws_iam_policy_document.operator_boundary.json
}

# Operator identity policy (still limited; boundary is an additional ceiling).
data "aws_iam_policy_document" "operator" {
  statement {
    sid       = "DescribeAndLogs"
    effect    = "Allow"
    actions   = [
      "ec2:Describe*",
      "cloudwatch:Describe*",
      "cloudwatch:Get*",
      "cloudwatch:List*",
      "logs:Describe*",
      "logs:Get*",
      "logs:List*",
      "logs:FilterLogEvents",
    ]
    resources = ["*"]
  }

  dynamic "statement" {
    for_each = var.operator_bucket_arn == "" ? [] : [var.operator_bucket_arn]
    content {
      sid       = "OptionalSandboxBucketRead"
      effect    = "Allow"
      actions   = ["s3:ListBucket", "s3:GetObject"]
      resources = [statement.value, "${statement.value}/*"]
    }
  }
}

resource "aws_iam_policy" "operator" {
  name        = "${var.name_prefix}-operator"
  description = "Lab least-privilege operator policy."
  policy      = data.aws_iam_policy_document.operator.json
}

resource "aws_iam_group_policy_attachment" "operator" {
  group      = aws_iam_group.app_operator.name
  policy_arn = aws_iam_policy.operator.arn
}

# Operators assume this role with MFA (IA-2). Attach the same permission
# boundary so even if someone later attaches a broader policy, the ceiling holds.
resource "aws_iam_role" "operator" {
  name                 = "${var.name_prefix}-operator-role"
  permissions_boundary = aws_iam_policy.operator_boundary.arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action = "sts:AssumeRole"
        Condition = {
          Bool = {
            "aws:MultiFactorAuthPresent" = "true"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "operator_role" {
  role       = aws_iam_role.operator.name
  policy_arn = aws_iam_policy.operator.arn
}

# Break-glass: AWS-managed AdministratorAccess is attached to the GROUP in this
# lab so you can see the anti-pattern vs. the intended MFA requirement.
# In a real design, prefer a carefully tested emergency role, hardware MFA,
# and alerting on use — and never a long-lived access key.
resource "aws_iam_group_policy_attachment" "break_glass_admin" {
  group      = aws_iam_group.break_glass.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
