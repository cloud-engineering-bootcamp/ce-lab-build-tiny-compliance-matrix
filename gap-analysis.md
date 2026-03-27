# Compliance Gap Analysis
**Project:** aws-capstone
**Date:** 2026-03-27
**Based on:** CIS AWS Foundations Benchmark v1.5.0

---

## Executive Summary

17 CIS controls were assessed. 13 are compliant. 4 gaps identified: 2 missing controls (HIGH) and 2 partial implementations (MEDIUM). No CRITICAL gaps — SSH access, public S3, and root MFA are all secured.

---

## Critical Gaps (Immediate Action Required)

> None — no critical-severity gaps identified.

---

## High Priority Gaps

### 1. [CIS 4.1] No CloudWatch alarm for unauthorized API calls
- **Control:** A log metric filter and alarm must exist for unauthorized API calls
- **Current State:** CloudWatch metric filters and alarms not deployed for this event type
- **Risk:** Security incidents (credential misuse, enumeration attacks) go undetected until manual log review
- **Affected Resources:** CloudWatch, CloudTrail log group
- **Remediation:**
  ```hcl
  # Add to terraform/monitoring.tf
  resource "aws_cloudwatch_log_metric_filter" "unauthorized_api" {
    name           = "UnauthorizedAPICalls"
    log_group_name = aws_cloudwatch_log_group.cloudtrail.name
    pattern        = "{ ($.errorCode = \"*UnauthorizedAccess*\") || ($.errorCode = \"AccessDenied\") }"

    metric_transformation {
      name      = "UnauthorizedAPICalls"
      namespace = "CISBenchmark"
      value     = "1"
    }
  }

  resource "aws_cloudwatch_metric_alarm" "unauthorized_api" {
    alarm_name          = "cis-4-1-unauthorized-api-calls"
    comparison_operator = "GreaterThanOrEqualToThreshold"
    evaluation_periods  = 1
    metric_name         = "UnauthorizedAPICalls"
    namespace           = "CISBenchmark"
    period              = 300
    statistic           = "Sum"
    threshold           = 1
    alarm_actions       = [aws_sns_topic.security_alerts.arn]
  }
  ```
- **Timeline:** 2 days
- **Owner:** Platform team

---

### 2. [CIS 4.3] No CloudWatch alarm for root account usage
- **Control:** A log metric filter and alarm must exist for root account login/usage events
- **Current State:** No alarm exists for `{ $.userIdentity.type = "Root" }` log pattern
- **Risk:** Root account compromise or misuse goes undetected in real time
- **Affected Resources:** CloudWatch, CloudTrail log group
- **Remediation:**
  ```hcl
  resource "aws_cloudwatch_log_metric_filter" "root_usage" {
    name           = "RootAccountUsage"
    log_group_name = aws_cloudwatch_log_group.cloudtrail.name
    pattern        = "{ $.userIdentity.type = \"Root\" && $.userIdentity.invokedBy NOT EXISTS && $.eventType != \"AwsServiceEvent\" }"

    metric_transformation {
      name      = "RootAccountUsage"
      namespace = "CISBenchmark"
      value     = "1"
    }
  }

  resource "aws_cloudwatch_metric_alarm" "root_usage" {
    alarm_name          = "cis-4-3-root-account-usage"
    comparison_operator = "GreaterThanOrEqualToThreshold"
    evaluation_periods  = 1
    metric_name         = "RootAccountUsage"
    namespace           = "CISBenchmark"
    period              = 300
    statistic           = "Sum"
    threshold           = 1
    alarm_actions       = [aws_sns_topic.security_alerts.arn]
  }
  ```
- **Timeline:** 2 days (can be done in same PR as CIS 4.1)
- **Owner:** Platform team

---

## Medium Priority Gaps

### 3. [CIS 3.7] CloudTrail logs not encrypted with KMS CMK
- **Control:** CloudTrail S3 bucket or trail should use a customer-managed KMS key
- **Current State:** CloudTrail S3 bucket uses AES-256 (SSE-S3), not a CMK. `KMSKeyId` absent from trail config.
- **Risk:** Reduced key rotation control; cannot restrict CloudTrail log decryption to specific IAM principals
- **Affected Resources:** CloudTrail trail, S3 bucket `capstone-cloudtrail-logs`
- **Remediation:**
  ```hcl
  resource "aws_kms_key" "cloudtrail" {
    description             = "KMS key for CloudTrail log encryption"
    deletion_window_in_days = 7
    enable_key_rotation     = true
  }

  # Update aws_cloudtrail resource:
  kms_key_id = aws_kms_key.cloudtrail.arn
  ```
- **Timeline:** 1 week
- **Owner:** Platform team

---

### 4. [CIS 1.22] IAM Access Analyzer not confirmed enabled
- **Control:** IAM Access Analyzer should be enabled to identify resources shared with external entities
- **Current State:** Not verified in current Terraform config; may not be deployed
- **Risk:** Unintentional external sharing of S3 buckets, KMS keys, IAM roles goes undetected
- **Affected Resources:** IAM Access Analyzer (account-level service)
- **Remediation:**
  ```hcl
  resource "aws_accessanalyzer_analyzer" "default" {
    analyzer_name = "capstone-access-analyzer"
    type          = "ACCOUNT"
  }
  ```
- **Timeline:** 1 week
- **Owner:** Security team

---

## Remediation Plan

| Week | Actions | Owner | Controls |
|------|---------|-------|----------|
| Week 1 (by 2026-04-03) | Deploy CloudWatch metric filters + alarms for unauthorized API calls and root usage | Platform | CIS 4.1, 4.3 |
| Week 2 (by 2026-04-10) | Enable IAM Access Analyzer in Terraform | Security | CIS 1.22 |
| Week 3 (by 2026-04-17) | Add KMS CMK for CloudTrail log encryption | Platform | CIS 3.7 |
| Week 4 (by 2026-04-24) | Re-run evidence collection and update compliance matrix | Security | All |

---

## Resources Required

| Team | Effort | Tasks |
|------|--------|-------|
| Platform team | ~3 days | CloudWatch alarms (4.1, 4.3), KMS key (3.7) |
| Security team | ~1 day | Access Analyzer (1.22), validation of remediations |

---

## Controls with No Gaps (Reference)

The following controls were assessed and confirmed compliant:

| ID | Control |
|----|---------|
| 1.4 | No root access keys |
| 1.5 | Root MFA enabled |
| 1.10 | MFA for all console IAM users |
| 1.16 | IAM policies on groups/roles only |
| 2.1.1 | S3 server-side encryption enabled |
| 2.1.2 | S3 public access blocked |
| 2.2.1 | EBS/RDS volumes encrypted |
| 2.3.1 | RDS not publicly accessible |
| 3.1 | CloudTrail enabled in all regions |
| 3.2 | CloudTrail log file validation enabled |
| 5.1 | No SSH from 0.0.0.0/0 |
| 5.2 | No RDP from 0.0.0.0/0 |
| 5.4 | Default VPC SG restricts all traffic |
