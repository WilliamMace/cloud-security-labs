# Lab 3 — Encryption, KMS, and Misconfiguration Scan

**Status:** Template only. **Not executed** in this repository. Validate in a personal AWS account before any apply.

## Objective

Practice data-at-rest protection and a first pass at configuration compliance:

1. Create a customer-managed KMS key with a conservative key policy and automatic rotation
2. Create an S3 bucket that requires encryption with that key and denies unencrypted `PutObject`
3. Enable AWS Config (in a constrained way) with managed rules for S3 encryption, S3 public access, and CloudTrail enabled
4. Run a small Python **scan skeleton** that reads a local JSON export (or AWS Config CLI output you save yourself) and reports failing resources

The scan script can run **offline** against the included sample export so you can see the report format without calling AWS. When you are in your personal account, you may point it at a file you export from Config or the CLI.

## What you will create (when you apply this in your account)

- One customer-managed KMS key and alias
- One encrypted sandbox bucket and a Config snapshot bucket (names are prefixed)
- An IAM role for AWS Config
- A configuration recorder and delivery channel (account-level resources — review carefully if Config is already in use)
- Three managed Config rules

**AWS Config and configuration recording can be relatively expensive.** Use a personal sandbox, review current Config pricing, and destroy the recorder when the lab is finished. If Config is already enabled in the account, set `manage_config_recorder = false` and attach only the rules if appropriate — or skip the Terraform entirely and use the offline scanner.

## NIST SP 800-53 Rev. 5 focus

See [`mappings/nist-800-53.md`](mappings/nist-800-53.md). Primary: SC-12, SC-13, SC-28, CM-6, RA-5, AU-2 (trail-enabled rule). Related: SI-2 (finding follow-up).

## How to use this template

Terraform (optional; only in a personal account you understand):

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
# terraform apply    # only after review
# terraform destroy
```

Offline scanner (no network required):

```bash
cd ../scripts
python3 scan_misconfigurations.py --input ../scripts/sample_config_export.json
```

The sample export is synthetic. It does not come from a real account.

## Validation checks (for you to perform)

- Key rotation is enabled; the key policy does not grant `kms:*` to the world.
- Bucket default encryption is the CMK; unencrypted puts are denied by policy.
- Public access is blocked on both buckets.
- Config rules report expected compliance after you (optionally) create a compliant and a non-compliant test object or bucket in the sandbox.
- The offline scanner flags the intentional failures in `sample_config_export.json`.

## Cleanup

Destroy Terraform resources. Disable or stop the Config recorder if it still exists. Schedule key deletion only if no objects still depend on the key; key deletion has a waiting period.

Views my own.
