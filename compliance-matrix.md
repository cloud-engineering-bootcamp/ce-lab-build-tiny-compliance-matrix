# CIS AWS Foundations Benchmark Compliance Matrix

## Lab Environment

This compliance matrix is based on a simulated CIS AWS Foundations Benchmark v1.4.0 assessment.

AWS Security Hub could not be enabled in the lab AWS account because the account uses the AWS Free account plan. Therefore, Security Hub findings used in this assessment are simulated for educational purposes.

The evidence files and automation workflow demonstrate how the same assessment would be performed in an AWS account with Security Hub available.

## Compliance Matrix

| CIS ID | AWS Control | Control Requirement | Implementation | Evidence | Status | Owner | Priority |
|---|---|---|---|---|---|---|---|
| 1.4 | IAM.4 | Root user access keys should not exist | Root account has no active access keys | `audit-evidence/iam-credential-report.csv` | ✅ Compliant | Security | - |
| 1.5 | IAM.9 | MFA should be enabled for the root user | Root account MFA is not enabled | `audit-evidence/iam-account-summary.json` | ❌ Non-Compliant | Security | Critical |
| 1.10 | IAM.5 | MFA should be enabled for IAM users with console access | MFA enabled for IAM console user | `audit-evidence/iam-credential-report.csv` | ✅ Compliant | Security | - |
| 1.14 | IAM.3 | IAM access keys should be rotated within 90 days | Active IAM access key is within the permitted rotation period | `audit-evidence/iam-credential-report.csv` | ✅ Compliant | Security | - |
| 1.16 | IAM.1 | IAM policies should not allow full administrative privileges | Application policy uses restricted permissions rather than wildcard administrative access | `audit-evidence/iam-policy-summary.json` | ✅ Compliant | Security | - |
| 2.1.2 | S3.5 | S3 buckets should require requests to use SSL | Bucket policy denies requests where SecureTransport is false | `audit-evidence/s3-bucket-policy.json` | ✅ Compliant | Platform | - |
| 2.2.1 | EC2.7 | EBS default encryption should be enabled | EBS encryption by default is enabled | `audit-evidence/ebs-encryption.json` | ✅ Compliant | Platform | - |
| 3.1 | CloudTrail.1 | CloudTrail should have at least one multi-Region trail | Multi-Region audit trail is configured | `audit-evidence/cloudtrail-config.json` | ✅ Compliant | Platform | - |
| 3.2 | CloudTrail.4 | CloudTrail log file validation should be enabled | Multi-Region trail exists but log file validation is disabled | `audit-evidence/cloudtrail-config.json` | ❌ Non-Compliant | Platform | High |
| 4.3 | CloudWatch.1 | A metric filter and alarm should exist for root account usage | No CloudWatch metric alarm exists for root-user activity | `audit-evidence/cloudwatch-alarms.json` | ❌ Non-Compliant | Platform | High |
| 5.1 | EC2.21 | Network ACLs should not expose SSH or RDP to the internet | NACL permits inbound TCP 22 and 3389 from `0.0.0.0/0` | `audit-evidence/network-acls.json` | ❌ Non-Compliant | DevOps | Critical |
| 5.3 | EC2.2 | Default security groups should not allow inbound or outbound traffic | Default security group permits unrestricted outbound traffic and internal group traffic | `audit-evidence/security-groups.json` | ❌ Non-Compliant | DevOps | High |

## Compliance Summary

- Total controls assessed: 12
- Compliant controls: 7
- Non-compliant controls: 5
- Compliance percentage: 58.3%

## Priority Summary

### Critical

- CIS 1.5 / IAM.9: Root account MFA is not enabled.
- CIS 5.1 / EC2.21: Network ACL exposes SSH and RDP to the internet.

### High

- CIS 3.2 / CloudTrail.4: CloudTrail log file validation is disabled.
- CIS 4.3 / CloudWatch.1: Root-user activity alarm is missing.
- CIS 5.3 / EC2.2: Default security group is not sufficiently restricted.

## Status Legend

- ✅ Compliant: Control requirements are satisfied.
- ❌ Non-Compliant: Control requirements are not satisfied and remediation is required.
- ⚠️ Review: Additional validation is required.
- N/A: Control is not applicable to the assessed environment.

## Evidence Approach

Evidence is stored in the `audit-evidence` directory. Each control is mapped to one or more evidence artifacts that demonstrate the assessed configuration.

Because Security Hub is unavailable in the AWS Free-plan account used for this lab, the Security Hub findings and corresponding AWS configuration evidence are simulated and clearly marked as such.
