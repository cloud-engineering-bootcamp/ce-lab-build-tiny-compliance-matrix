# CIS AWS Foundations Benchmark Compliance Matrix

**Account:** 193281220051
**Framework:** CIS AWS Foundations Benchmark v1.4.0 (via Security Hub)
**Assessment date:** 2026-08-28
**Prepared by:** Adnan Nooruddin
**Evidence bundle:** `audit-evidence-2026-08-28/`

## Status legend

| Symbol | Meaning |
|--------|---------|
| ✅ Compliant | Control implemented and evidence verified |
| ⚠️ Partial / TODO | Partially implemented or planned, not yet verified |
| ❌ Non-compliant | Control failing, remediation required |

## Matrix

| ID | Control | Implementation | Evidence | Status | Owner | Priority |
|------|---------|----------------|----------|--------|-------|----------|
| 1.4 | No root user access key exists | Root account has no access keys; enforced by policy and quarterly review | `iam-credential-report.csv` (root row: `access_key_1_active=false`, `access_key_2_active=false`) | ✅ Compliant | Security | - |
| 1.5 | MFA enabled for root user | Hardware MFA token registered to root; stored in safe | `iam-credential-report.csv` (`mfa_active=true`); IAM console screenshot `screenshots/` | ✅ Compliant | Security | - |
| 1.6 | Hardware MFA enabled for root user | Hardware (not virtual) MFA device used for root | IAM Account Summary export; manual attestation | ⚠️ Partial | Security | Medium |
| 1.8 | IAM password policy requires minimum length ≥ 14 | Account password policy set to 14 chars, complexity on | `aws iam get-account-password-policy` output (to be added to evidence bundle) | ⚠️ TODO | Security | Medium |
| 1.12 | No IAM user has two active access keys | Single-key policy; CI checks credential report weekly | `iam-credential-report.csv` (per-user key columns) | ✅ Compliant | Security | - |
| 1.14 | Access keys rotated every 90 days | Rotation runbook + credential report alerting | `iam-credential-report.csv` (`access_key_1_last_rotated`) | ⚠️ Partial | Security | High |
| 2.1.1 | S3 buckets enforce server-side encryption | SSE-S3/KMS default encryption via account setting + SCP | Config rule `s3-bucket-server-side-encryption-enabled` | ⚠️ TODO | Platform | High |
| 3.1 | CloudTrail enabled in all regions | Multi-region org trail `org-trail` active | `cloudtrail-config.json` (`IsMultiRegionTrail=true`) | ✅ Compliant | Platform | - |
| 3.2 | CloudTrail log file validation enabled | `LogFileValidationEnabled=true` on org trail | `cloudtrail-config.json` | ✅ Compliant | Platform | - |
| 3.5 | AWS Config enabled in all regions | **Not enabled** — service-linked role / recorder missing | `config-compliance.json` (empty); Security Hub finding `AWS Config should be enabled...` = **FAILED / CRITICAL** | ❌ Non-compliant | Platform | Critical |
| 3.6 | S3 bucket access logging enabled on CloudTrail bucket | Target logging bucket configured | `cloudtrail-config.json` (`S3BucketName`); bucket logging export TBD | ⚠️ TODO | Platform | Medium |
| 4.1 | Log metric filter & alarm for unauthorized API calls | Metric filter + SNS alarm on CloudTrail log group | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | Platform | High |
| 4.3 | Log metric filter & alarm for root account usage | Metric filter + SNS alarm | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | Platform | High |
| 4.4 | Log metric filter & alarm for IAM policy changes | Metric filter + SNS alarm | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | Platform | Medium |
| 4.5 | Log metric filter & alarm for CloudTrail config changes | Metric filter + SNS alarm | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | Platform | Medium |
| 4.6 | Log metric filter & alarm for console auth failures | Metric filter + SNS alarm | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | Platform | Medium |
| 4.7 | Log metric filter & alarm for CMK disable/scheduled deletion | Metric filter + SNS alarm | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | Security | Medium |
| 4.8 | Log metric filter & alarm for S3 bucket policy changes | Metric filter + SNS alarm | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | Platform | Medium |
| 4.9 | Log metric filter & alarm for AWS Config config changes | Metric filter + SNS alarm | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | Platform | Medium |
| 4.10 | Log metric filter & alarm for security group changes | Metric filter + SNS alarm | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | DevOps | Medium |
| 4.11 | Log metric filter & alarm for NACL changes | Metric filter + SNS alarm | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | DevOps | Low |
| 4.12 | Log metric filter & alarm for network gateway changes | Metric filter + SNS alarm | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | DevOps | Low |
| 4.13 | Log metric filter & alarm for route table changes | Metric filter + SNS alarm | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | DevOps | Low |
| 4.14 | Log metric filter & alarm for VPC changes | Metric filter + SNS alarm | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | DevOps | Low |
| 4.15 | Log metric filter & alarm for console sign-in without MFA | Metric filter + SNS alarm | Security Hub finding = **FAILED / LOW** | ❌ Non-compliant | Security | High |
| 5.2 | No security group allows ingress SSH (22) from 0.0.0.0/0 | Config rule `restricted-ssh` + SCP guardrail | Config disabled — cannot evidence (see 3.5) | ⚠️ Unknown | DevOps | High |
| 5.3 | No security group allows ingress RDP (3389) from 0.0.0.0/0 | Config rule `restricted-common-ports` | Config disabled — cannot evidence (see 3.5) | ⚠️ Unknown | DevOps | High |
| 5.4 | Default security group of every VPC restricts all traffic | Terraform module strips default SG rules | VPC export TBD; Config rule `vpc-default-security-group-closed` | ⚠️ TODO | DevOps | Medium |

## Summary

| Status | Count |
|--------|-------|
| ✅ Compliant | 5 |
| ⚠️ Partial / TODO / Unknown | 8 |
| ❌ Non-compliant | 15 |
| **Total controls tracked** | **28** |

**Compliance rate (verified):** 5 / 28 ≈ 18%

Root causes cluster into two themes:
1. **AWS Config is disabled** (CIS 3.5) — blocks evidence for all Config-rule-based controls (5.x) and lowers the overall Security Hub score.
2. **CloudWatch log metric filters / alarms were never provisioned** (CIS 4.1–4.15) — 15 findings, mostly LOW severity but cheap to fix in bulk with one CloudFormation/Terraform module.
