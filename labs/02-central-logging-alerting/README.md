# Lab 2 — Central Logging and Alerting

**Status:** Template only. **Not executed** in this repository. Validate in a personal AWS account before any apply.

## Objective

Stand up a minimal, central audit trail and a first layer of alerting:

1. An encrypted, private S3 bucket for CloudTrail logs, with a bucket policy that allows only CloudTrail to write
2. A multi-region CloudTrail management-event trail that delivers to that bucket
3. Amazon GuardDuty in the selected region (finding destination is the default; you will review findings in the console)
4. CloudWatch metric filters and alarms for a few high-value API events (unauthorized API calls, console login without MFA, and KMS key disable/deletion)

This lab complements Lab 1 (IAM events become reviewable) and the sample SSP controls AU-2, AU-3, AU-6, AU-12, SI-4, and IR-4.

## What you will create (when you apply this in your account)

- S3 log-archive bucket with encryption, public-access block, and lifecycle configuration (transition or expire comments are in the template)
- CloudTrail trail (management events, multi-region)
- CloudWatch log group plus metric filters and SNS email subscription (you must confirm the subscription)
- GuardDuty detector

## Costs and safety

CloudTrail, S3 storage, GuardDuty, and CloudWatch metrics/alarms incur charges. Use a personal sandbox, set a budget alarm in the billing console (outside this template), and run `terraform destroy` when finished. GuardDuty is especially easy to forget — destroy the detector when the lab ends.

## NIST SP 800-53 Rev. 5 focus

See [`mappings/nist-800-53.md`](mappings/nist-800-53.md). Primary: AU-2, AU-3, AU-6, AU-12, SI-4. Related: IR-4, SC-28 (log bucket encryption), SC-7 (no public bucket).

## How to use this template

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# set a unique bucket prefix and an email you control for alarm notifications
terraform init
terraform plan
# only if you have reviewed the plan in YOUR personal account:
# terraform apply
# confirm the SNS subscription in your email, or alarms will not deliver
# when finished:
# terraform destroy
```

If the bucket name is already taken, change `name_prefix`. Bucket names are globally unique.

## Validation checks (for you to perform)

- The trail is logging and a `AWSLogs/` prefix appears in the bucket after a few minutes of activity (for example, `aws sts get-caller-identity` and a console login).
- The log bucket is not public, has encryption, and denies non-HTTPS access (policy).
- GuardDuty detector status is `ENABLED`.
- A test event can satisfy at least one metric filter (carefully; do not disable customer-managed keys you still need). Prefer reviewing filter patterns and a synthetic log event if you are unsure.
- SNS email subscription is confirmed.

## Cleanup

`terraform destroy`. Empty the log bucket if destroy fails on a non-empty bucket (the template enables force-destroy only when `enable_bucket_force_destroy` is true — default is false so you must decide). Confirm GuardDuty is disabled after destroy.

Views my own.
