# Cloud Security Labs

This repository contains **three hands-on lab templates** for a personal AWS account. Each lab is a learning exercise that ties a common cloud security control to NIST SP 800-53 Revision 5 language.

The labs are designed to help me practice the kind of work I would discuss in ISSO, cloud GRC, and cloud security engineering conversations: least privilege and MFA, centralized logging and detection, and encryption with misconfiguration detection.

## Important — templates only

**These templates have not been executed in this repository.** I have not applied them to an AWS account as part of publishing this sample. There is no `terraform.tfstate`, no live account identifier, and no claim that the modules have been validated against a real environment.

If you use this material:

- Run it only in an AWS account **you own and control** (a personal sandbox), never in an employer, customer, or government account.
- Review and adapt every resource name, region, and IAM policy before `terraform plan` or `terraform apply`.
- Expect to pay small AWS charges if you apply the templates (CloudTrail, GuardDuty, KMS, Config, and log storage can incur cost). Destroy resources when the lab is finished.
- Do not commit access keys, account IDs, or state files. See `.gitignore`.

## Labs

| Lab | Topic | What you practice |
| --- | --- | --- |
| [01 — IAM least privilege and MFA](labs/01-iam-least-privilege-mfa/) | IAM groups, permission boundaries, MFA-conditioned policies, password policy | Access control design and 800-53 mapping (this lab is fully mapped) |
| [02 — Central logging and alerting](labs/02-central-logging-alerting/) | CloudTrail, log archive bucket, GuardDuty, CloudWatch alarms | Audit generation, review, and monitoring |
| [03 — Encryption, KMS, and misconfiguration scan](labs/03-encryption-kms-misconfig-scan/) | Customer-managed keys, encrypted buckets, AWS Config rules, a scan script skeleton | Cryptography at rest and configuration compliance |

Each lab has a write-up (`README.md`), a Terraform skeleton (`terraform/`), and a NIST SP 800-53 mapping (`mappings/nist-800-53.md`). Lab 1's mapping is complete for the controls the lab is intended to demonstrate. Labs 2 and 3 include a concise mapping to the most relevant controls.

## Suggested order

Complete lab 1, then lab 2, then lab 3. Later labs assume you are comfortable with Terraform init/plan/apply/destroy and with not using long-lived access keys (use an IAM role or a short-lived profile in your personal account).

## Requirements (when you are ready to run them)

- A personal AWS account and a user or role that can create IAM, S3, CloudTrail, GuardDuty, KMS, Config, and CloudWatch resources
- Terraform 1.5 or later (recommended)
- AWS CLI v2, configured for the sandbox account
- Permission and budget to enable GuardDuty and AWS Config in that account

None of these tools need to be run to review the repository.

## What this repository is not

- Not production modules, not a Terraform registry product, and not an AWS official sample
- Not evidence from any employer or government system
- Not a complete 800-53 baseline or a FedRAMP package

## License

MIT License. AWS and NIST names are used only to identify public services and public standards.

Views my own.
