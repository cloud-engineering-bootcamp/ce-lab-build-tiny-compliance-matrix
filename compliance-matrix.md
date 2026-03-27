# CIS AWS Foundations Benchmark Compliance Matrix
**Project:** aws-capstone
**Assessment Date:** 2026-03-27
**Assessor:** Platform/Security Team
**Benchmark Version:** CIS AWS Foundations Benchmark v1.5.0

---

| ID | Control | Implementation | Evidence | Status | Owner | Priority |
|----|---------|----------------|----------|--------|-------|----------|
| 1.4 | No root user access key exists | Root account has no programmatic access keys; all automation uses IAM roles | `audit-evidence/iam-credential-report.csv` — root row shows `access_key_1_active = false` | ✅ Compliant | Security | — |
| 1.5 | MFA enabled for root user | Hardware MFA device configured on root account | `audit-evidence/iam-account-summary.json` — `AccountMFAEnabled: 1` | ✅ Compliant | Security | — |
| 1.10 | MFA enabled for all IAM users with console access | MFA enforced via IAM policy `DenyWithoutMFA`; CI/CD uses OIDC (no console users) | `audit-evidence/iam-credential-report.csv` — all console users show `mfa_active = true` | ✅ Compliant | Security | — |
| 1.16 | IAM policies attached only to groups or roles | No inline policies on users; all permissions via roles (`capstone-prod-app-role`, GitHub OIDC role) | `audit-evidence/iam-policies.json` | ✅ Compliant | Platform | — |
| 1.22 | IAM Access Analyzer enabled | IAM Access Analyzer enabled in us-east-1 to detect unintended external access | `audit-evidence/access-analyzer.json` | ⚠️ TODO | Security | High |
| 2.1.1 | S3 buckets have server-side encryption enabled | All S3 buckets (state, config, logs) use AES-256 default encryption enforced in Terraform | `audit-evidence/s3-encryption.json` — `ServerSideEncryptionConfiguration` present on all buckets | ✅ Compliant | Platform | — |
| 2.1.2 | S3 buckets have public access blocked | `block_public_acls`, `block_public_policy`, `ignore_public_acls`, `restrict_public_buckets` all `true` in Terraform | `audit-evidence/s3-public-access.json` | ✅ Compliant | Platform | — |
| 2.2.1 | EBS volumes are encrypted | RDS storage encrypted at rest; EC2 root volumes encrypted via launch template | `audit-evidence/rds-config.json`, `audit-evidence/ec2-launch-template.json` | ✅ Compliant | Platform | — |
| 2.3.1 | RDS instances are not publicly accessible | RDS deployed in private subnets (`db_subnet_group`), `publicly_accessible = false` in Terraform | `audit-evidence/rds-config.json` — `PubliclyAccessible: false` | ✅ Compliant | Platform | — |
| 3.1 | CloudTrail enabled in all regions | Multi-region CloudTrail trail active, logs delivered to S3 with 90-day retention | `audit-evidence/cloudtrail-config.json` — `IsMultiRegionTrail: true` | ✅ Compliant | Platform | — |
| 3.2 | CloudTrail log file validation enabled | Log file validation enabled to detect tampering | `audit-evidence/cloudtrail-config.json` — `LogFileValidationEnabled: true` | ✅ Compliant | Platform | — |
| 3.7 | CloudTrail logs encrypted at rest using KMS CMK | CloudTrail S3 bucket uses AES-256; KMS CMK encryption not yet configured | `audit-evidence/cloudtrail-config.json` — `KMSKeyId` field absent | ⚠️ TODO | Platform | Medium |
| 4.1 | CloudWatch alarm for unauthorized API calls | Metric filter + SNS alarm for `UnauthorizedAttempt` events not yet deployed | `audit-evidence/cloudwatch-alarms.json` — alarm absent | ❌ Missing | Platform | High |
| 4.3 | CloudWatch alarm for root account usage | SNS alarm for root `ConsoleLogin` events not yet deployed | `audit-evidence/cloudwatch-alarms.json` — alarm absent | ❌ Missing | Security | High |
| 5.1 | No security groups allow unrestricted SSH (port 22) from 0.0.0.0/0 | SSH disabled; access via SSM Session Manager only. AWS Config rule `INCOMING_SSH_DISABLED` reports COMPLIANT | `audit-evidence/config-compliance.json` — `INCOMING_SSH_DISABLED: COMPLIANT` | ✅ Compliant | DevOps | — |
| 5.2 | No security groups allow unrestricted RDP (port 3389) from 0.0.0.0/0 | No Windows instances; all SGs reviewed — no port 3389 rules exist | `audit-evidence/config-compliance.json` | ✅ Compliant | DevOps | — |
| 5.4 | Default VPC security group restricts all traffic | Default VPC SG has no inbound/outbound rules; all workloads use custom SGs | `audit-evidence/securityhub-findings.json` | ✅ Compliant | Platform | — |

---

## Summary

| Status | Count |
|--------|-------|
| ✅ Compliant | 13 |
| ⚠️ TODO | 2 |
| ❌ Missing | 2 |
| **Total Controls** | **17** |

**Overall Compliance Score: 76%** (13/17 controls passing)

---

## Notes
- Evidence collected via `scripts/collect-evidence.sh` on 2026-03-27
- CIS controls not listed here are either not applicable to this architecture or covered by AWS-managed services
- Re-assessment scheduled after remediation of HIGH priority gaps
