import json
import csv
from pathlib import Path
from collections import Counter

INPUT_FILE = Path("audit-evidence/securityhub-findings.json")
OUTPUT_FILE = Path("compliance-report.csv")

if not INPUT_FILE.exists():
    raise SystemExit(f"ERROR: Missing input file: {INPUT_FILE}")

with INPUT_FILE.open("r", encoding="utf-8") as f:
    data = json.load(f)

findings = data.get("Findings", [])

if not findings:
    raise SystemExit("ERROR: No findings found in securityhub-findings.json")

with OUTPUT_FILE.open("w", newline="", encoding="utf-8") as f:
    writer = csv.writer(f)

    writer.writerow([
        "CIS Control",
        "AWS Security Hub Control",
        "Control",
        "Status",
        "Resource",
        "Severity",
        "Owner",
        "Priority",
        "Evidence",
        "Simulation"
    ])

    for finding in findings:
        compliance = finding.get("Compliance", {})
        product_fields = finding.get("ProductFields", {})
        resources = finding.get("Resources", [])

        cis_control = product_fields.get("CISRequirement", "N/A")
        aws_control = compliance.get("SecurityControlId", "N/A")
        status = compliance.get("Status", "UNKNOWN")
        severity = finding.get("Severity", {}).get("Label", "N/A")
        title = finding.get("Title", "N/A")

        if resources:
            resource = resources[0].get("Id", "N/A")
        else:
            resource = "N/A"

        # Map ownership, priority and evidence
        mappings = {
            "IAM.4": (
                "Security",
                "-",
                "audit-evidence/iam-credential-report.csv"
            ),
            "IAM.9": (
                "Security",
                "Critical",
                "audit-evidence/iam-account-summary.json"
            ),
            "IAM.5": (
                "Security",
                "-",
                "audit-evidence/iam-credential-report.csv"
            ),
            "IAM.3": (
                "Security",
                "-",
                "audit-evidence/iam-credential-report.csv"
            ),
            "IAM.1": (
                "Security",
                "-",
                "audit-evidence/iam-policy-summary.json"
            ),
            "S3.5": (
                "Platform",
                "-",
                "audit-evidence/s3-bucket-policy.json"
            ),
            "EC2.7": (
                "Platform",
                "-",
                "audit-evidence/ebs-encryption.json"
            ),
            "CloudTrail.1": (
                "Platform",
                "-",
                "audit-evidence/cloudtrail-config.json"
            ),
            "CloudTrail.4": (
                "Platform",
                "High",
                "audit-evidence/cloudtrail-config.json"
            ),
            "CloudWatch.1": (
                "Platform",
                "High",
                "audit-evidence/cloudwatch-alarms.json"
            ),
            "EC2.21": (
                "DevOps",
                "Critical",
                "audit-evidence/network-acls.json"
            ),
            "EC2.2": (
                "DevOps",
                "High",
                "audit-evidence/security-groups.json"
            )
        }

        owner, priority, evidence = mappings.get(
            aws_control,
            ("Unassigned", "Review", "N/A")
        )

        writer.writerow([
            cis_control,
            aws_control,
            title,
            status,
            resource,
            severity,
            owner,
            priority,
            evidence,
            "YES"
        ])

statuses = Counter(
    finding.get("Compliance", {}).get("Status", "UNKNOWN")
    for finding in findings
)

total = len(findings)
passed = statuses["PASSED"]
failed = statuses["FAILED"]

score = (passed / total * 100) if total else 0

print("=" * 60)
print("CIS COMPLIANCE REPORT GENERATED")
print("=" * 60)
print(f"Input file       : {INPUT_FILE}")
print(f"Output file      : {OUTPUT_FILE}")
print(f"Total controls   : {total}")
print(f"Passed           : {passed}")
print(f"Failed           : {failed}")
print(f"Compliance score : {score:.1f}%")
print(f"Simulation       : YES")
print("=" * 60)
