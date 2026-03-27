# Audit Evidence
**Collected:** 2026-03-27
**Project:** aws-capstone
**Benchmark:** CIS AWS Foundations Benchmark v1.5.0

## Files

| File | Source API | CIS Controls Evidenced |
|------|-----------|------------------------|
| `iam-credential-report.csv` | `aws iam get-credential-report` | 1.4, 1.5, 1.10 |
| `iam-account-summary.json` | `aws iam get-account-summary` | 1.5, 1.16 |
| `cloudtrail-config.json` | `aws cloudtrail describe-trails` | 3.1, 3.2, 3.7 |
| `config-compliance.json` | `aws configservice describe-compliance-by-config-rule` | 5.1, 5.2, 2.3.1 |
| `securityhub-findings.json` | `aws securityhub get-findings` | 1.22, 4.1, 4.3, 3.7 |
| `cloudwatch-alarms.json` | `aws cloudwatch describe-alarms` | 4.1, 4.3 |
| `s3-public-access.json` | `aws s3api get-public-access-block` | 2.1.1, 2.1.2 |
| `rds-config.json` | `aws rds describe-db-instances` | 2.2.1, 2.3.1 |

## Re-collecting Evidence

Run the collection script from the project root:

```bash
bash scripts/collect-evidence.sh
```

Output will be written to `audit-evidence-YYYY-MM-DD/` in the current directory.
