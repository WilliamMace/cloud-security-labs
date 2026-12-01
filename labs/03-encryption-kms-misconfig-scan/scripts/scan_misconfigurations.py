#!/usr/bin/env python3
"""Offline misconfiguration scan against a local Config-style JSON export.

This script does not call AWS or any network service. Point it at
sample_config_export.json (included) or at a file you exported yourself
from a personal sandbox.

Expected input shape (simplified, not a full AWS Config snapshot):

{
  "resources": [
    {
      "resourceType": "AWS::S3::Bucket",
      "resourceId": "example-bucket",
      "configuration": { ... }
    }
  ]
}
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path


def load_resources(path: Path) -> list[dict]:
    payload = json.loads(path.read_text(encoding="utf-8"))
    if not isinstance(payload, dict) or "resources" not in payload:
        raise ValueError("Input must be a JSON object with a 'resources' list.")
    resources = payload["resources"]
    if not isinstance(resources, list):
        raise ValueError("'resources' must be a list.")
    return resources


def findings_for(resource: dict) -> list[dict]:
    rtype = resource.get("resourceType", "")
    rid = resource.get("resourceId", "unknown")
    config = resource.get("configuration") or {}
    found: list[dict] = []

    if rtype == "AWS::S3::Bucket":
        encryption = config.get("encryption") or {}
        if not encryption.get("enabled"):
            found.append(
                {
                    "resource": rid,
                    "type": rtype,
                    "check": "s3-encryption-enabled",
                    "status": "FAIL",
                    "message": "Bucket default encryption is not enabled.",
                }
            )
        public = config.get("publicAccessBlock") or {}
        required = (
            "blockPublicAcls",
            "blockPublicPolicy",
            "ignorePublicAcls",
            "restrictPublicBuckets",
        )
        if not all(public.get(flag) for flag in required):
            found.append(
                {
                    "resource": rid,
                    "type": rtype,
                    "check": "s3-public-access-blocked",
                    "status": "FAIL",
                    "message": "One or more public-access block settings are missing or false.",
                }
            )
        if config.get("secureTransportOnly") is not True:
            found.append(
                {
                    "resource": rid,
                    "type": rtype,
                    "check": "s3-secure-transport",
                    "status": "FAIL",
                    "message": "Bucket policy does not clearly require HTTPS (secureTransportOnly).",
                }
            )

    if rtype == "AWS::CloudTrail::Trail":
        if not config.get("isLogging"):
            found.append(
                {
                    "resource": rid,
                    "type": rtype,
                    "check": "cloudtrail-logging",
                    "status": "FAIL",
                    "message": "Trail is not logging.",
                }
            )
        if not config.get("logFileValidationEnabled"):
            found.append(
                {
                    "resource": rid,
                    "type": rtype,
                    "check": "cloudtrail-log-validation",
                    "status": "FAIL",
                    "message": "Log file validation is disabled.",
                }
            )

    if rtype == "AWS::KMS::Key":
        if not config.get("keyRotationEnabled"):
            found.append(
                {
                    "resource": rid,
                    "type": rtype,
                    "check": "kms-rotation",
                    "status": "FAIL",
                    "message": "Automatic key rotation is disabled.",
                }
            )

    return found


def scan(resources: list[dict]) -> list[dict]:
    results: list[dict] = []
    for resource in resources:
        fails = findings_for(resource)
        if fails:
            results.extend(fails)
        else:
            results.append(
                {
                    "resource": resource.get("resourceId", "unknown"),
                    "type": resource.get("resourceType", "unknown"),
                    "check": "all-applicable",
                    "status": "PASS",
                    "message": "No issues in the offline rule set.",
                }
            )
    return results


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", required=True, help="Path to a local JSON export.")
    args = parser.parse_args(argv)

    path = Path(args.input)
    resources = load_resources(path)
    results = scan(resources)
    fails = [r for r in results if r["status"] == "FAIL"]

    print(f"Scanned {len(resources)} resource(s); {len(fails)} finding(s).")
    for row in results:
        print(f"{row['status']:4}  {row['check']:28}  {row['resource']}  {row['message']}")

    return 1 if fails else 0


if __name__ == "__main__":
    sys.exit(main())
