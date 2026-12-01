# Lab 1 — IAM Least Privilege and MFA

**Status:** Template only. **Not executed** in this repository. Validate in a personal AWS account before any apply.

## Objective

Build a small IAM design that demonstrates:

1. Separate job-function groups (SecurityReadOnly, AppOperator, BreakGlass)
2. Least-privilege managed-policy attachments and a permission boundary for operators
3. An account password policy
4. A policy that denies most actions when MFA is not present
5. A clearly marked emergency role that still requires MFA in the intended end state

This lab is the access-control companion to the fictional Acme Records Portal sample package. The resource names use a `lab-` prefix so they are obvious in a personal account.

## What you will create (when you apply this in your account)

- An IAM password policy
- Three IAM groups and two instance/user-style IAM policies (MFA enforcement, operator permission boundary)
- An IAM role that operators can assume only with MFA
- Outputs for group names and policy ARNs

The template does **not** create IAM users with access keys. Create any test users yourself, enable MFA, and add them to groups.

## NIST SP 800-53 Rev. 5 focus

This lab is fully mapped in [`mappings/nist-800-53.md`](mappings/nist-800-53.md). Primary controls: AC-2, AC-3, AC-6, AC-7, IA-2, IA-5. Related: AC-17, AU-2 (assumption of roles is in CloudTrail once logging is enabled).

## Prerequisites

- Personal AWS account (sandbox)
- Terraform >= 1.5 and AWS CLI v2
- Privileges to manage IAM (for a sandbox, `IAMFullAccess` plus the ability to set the account password policy is typically required)
- MFA device available for any test user you create

## How to use this template

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars — choose a unique name prefix and your account's region
terraform init
terraform plan
# only if you have reviewed the plan in YOUR personal account:
# terraform apply
# when finished:
# terraform destroy
```

Review the MFA deny policy carefully. An incorrect condition can lock you out of the console if you attach it to the only administrative user. Use a separate sandbox user for tests, and keep an account-recovery path you already understand.

## Validation checks (for you to perform)

- A user without MFA is denied typical management actions by the MFA policy.
- A user with MFA can assume the operator role and perform only the actions allowed by the operator policy plus the permission boundary.
- The SecurityReadOnly group cannot change IAM or KMS key material.
- Password policy settings match `terraform.tfvars`.
- No long-lived access keys were created by Terraform (confirm with `aws iam list-users` / access-key listings for any users you created manually).

## Cleanup

Run `terraform destroy` and delete any test users, access keys, or MFA devices you created manually.

## Safety notes

- Never apply this to an employer or customer account.
- Never commit `terraform.tfvars`, state files, or account IDs.
- This is not a complete enterprise IAM design (no AWS Organizations SCPs, no Identity Center, no permission guardrails at the org level).

Views my own.
