# Compliance Gap Analysis

## Lab Environment

This gap analysis is based on a simulated CIS AWS Foundations Benchmark v1.4.0 assessment.

AWS Security Hub could not be enabled in the lab account because the account uses the AWS Free account plan. Therefore, Security Hub findings and related evidence used in this analysis are simulated for educational purposes.

The objective is to demonstrate how failed CIS controls would be assessed, prioritized, assigned, and remediated in a production AWS environment.

## Critical Priority Gaps

### 1. CIS 1.5 / IAM.9 - Root Account MFA Not Enabled

**Affected Resource:**
AWS Root Account

**Evidence:**
`audit-evidence/iam-account-summary.json`

**Finding:**
The root account does not have MFA enabled.

**Risk:**
The AWS root account has unrestricted access to the entire account. If the root password is compromised and MFA is not enabled, an attacker could gain full administrative control over AWS resources, billing, IAM, and account-level settings.

**Potential Impact:**

- Complete AWS account compromise
- Unauthorized resource creation or deletion
- IAM privilege manipulation
- Data exposure
- Financial loss
- Loss of control over the AWS account

**Remediation:**
Enable MFA for the AWS root user. A hardware MFA device or strong virtual MFA device should be configured and tested.

**Owner:**
Security Team

**Priority:**
Critical

**Target Timeline:**
Immediate, within 1 day

**Validation:**
Verify that the root account reports MFA as enabled and confirm that Security Hub control IAM.9 transitions to PASSED.

---

### 2. CIS 5.1 / EC2.21 - Network ACL Exposes SSH and RDP to the Internet

**Affected Resource:**
`acl-0123456789abcdef0`

**Evidence:**
`audit-evidence/network-acls.json`

**Finding:**
The Network ACL permits inbound traffic from `0.0.0.0/0` to TCP ports 22 and 3389.

**Risk:**
SSH and RDP are common targets for brute-force attacks, credential stuffing, vulnerability exploitation, and unauthorized remote access.

Allowing unrestricted internet access to these administrative ports significantly increases the attack surface of the environment.

**Potential Impact:**

- Unauthorized remote access
- Brute-force attacks
- Credential compromise
- Malware deployment
- Lateral movement
- Host compromise

**Remediation:**
Remove unrestricted inbound rules for TCP ports 22 and 3389.

Administrative access should instead be restricted to trusted sources such as:

- Corporate VPN
- Bastion host
- AWS Systems Manager Session Manager
- Approved administrator CIDR ranges

**Owner:**
DevOps Team

**Priority:**
Critical

**Target Timeline:**
Immediate, within 1 day

**Validation:**
Review Network ACL rules and confirm that TCP ports 22 and 3389 are no longer exposed to `0.0.0.0/0`.

---

# High Priority Gaps

### 3. CIS 3.2 / CloudTrail.4 - CloudTrail Log File Validation Disabled

**Affected Resource:**
`security-audit-trail`

**Evidence:**
`audit-evidence/cloudtrail-config.json`

**Finding:**
CloudTrail is configured as a multi-Region trail, but log file validation is disabled.

**Risk:**
Without log file validation, it is harder to detect whether CloudTrail log files have been modified, deleted, or tampered with after delivery.

This reduces the integrity and forensic reliability of audit logs.

**Potential Impact:**

- Reduced audit-log integrity
- Difficulty detecting log tampering
- Weaker forensic evidence
- Reduced incident investigation capability
- Compliance deficiencies



**Owner:**

Platform Team

**Priority:**

High

**Target Timeline:**

Within 2 days


**Remediation:**
Enable CloudTrail log file validation for the audit trail.

Example AWS CLI remediation:

```bash
aws cloudtrail update-trail \
  --name security-audit-trail \
  --enable-log-file-validation
```


The completed file should look like this:

:::writing{variant="document" id="73418"}

# Compliance Gap Analysis

## Lab Environment

This gap analysis is based on a simulated CIS AWS Foundations Benchmark v1.4.0 assessment.

AWS Security Hub could not be enabled in the lab account because the account uses the AWS Free account plan. Therefore, Security Hub findings and related evidence used in this analysis are simulated for educational purposes.

The objective is to demonstrate how failed CIS controls would be assessed, prioritized, assigned, and remediated in a production AWS environment.

## Critical Priority Gaps

### 1. CIS 1.5 / IAM.9 - Root Account MFA Not Enabled

**Affected Resource:** AWS Root Account

**Evidence:** `audit-evidence/iam-account-summary.json`

**Finding:** The root account does not have MFA enabled.

**Risk:** The AWS root account has unrestricted access to the entire account. If the root password is compromised and MFA is not enabled, an attacker could gain full administrative control over AWS resources, IAM, billing, and account-level configuration.

**Remediation:** Enable MFA for the AWS root user using a hardware or secure virtual MFA device.

**Owner:** Security Team
**Priority:** Critical
**Target Timeline:** Immediate, within 1 day

### 2. CIS 5.1 / EC2.21 - Network ACL Exposes SSH and RDP

**Affected Resource:** `acl-0123456789abcdef0`

**Evidence:** `audit-evidence/network-acls.json`

**Finding:** The Network ACL permits inbound traffic from `0.0.0.0/0` to TCP ports 22 and 3389.

**Risk:** Unrestricted SSH and RDP expose administrative interfaces to brute-force attacks and exploitation.

**Remediation:** Remove unrestricted rules and restrict administrative access through a VPN, bastion host, Systems Manager Session Manager, or trusted CIDR ranges.

**Owner:** DevOps Team
**Priority:** Critical
**Target Timeline:** Immediate, within 1 day

## High Priority Gaps

### 3. CIS 3.2 / CloudTrail.4 - Log File Validation Disabled

**Evidence:** `audit-evidence/cloudtrail-config.json`

CloudTrail is multi-Region but log file validation is disabled, weakening log integrity and forensic reliability.

**Remediation:** Enable CloudTrail log file validation.

**Owner:** Platform Team
**Priority:** High
**Target Timeline:** Within 2 days

### 4. CIS 4.3 / CloudWatch.1 - Missing Root Activity Alarm

**Evidence:** `audit-evidence/cloudwatch-alarms.json`

No metric filter or alarm exists to detect root-user activity.

**Remediation:** Configure CloudTrail-to-CloudWatch integration, create a root-user metric filter, configure an alarm, and send notifications through SNS.

**Owner:** Platform Team
**Priority:** High
**Target Timeline:** Within 2 days

### 5. CIS 5.3 / EC2.2 - Default Security Group Allows Traffic

**Affected Resource:** `sg-0123456789abcdef0`

**Evidence:** `audit-evidence/security-groups.json`

The default security group contains permissive rules.

**Remediation:** Remove inbound and outbound permissions from the default group and use dedicated least-privilege application security groups.

**Owner:** DevOps Team
**Priority:** High
**Target Timeline:** Within 3 days

## Remediation Plan

**Day 1:** Enable root MFA and remove unrestricted SSH/RDP exposure.

**Days 2-3:** Enable CloudTrail log validation, configure root activity monitoring, and restrict the default security group.

**End of Week 1:** Re-run compliance checks and validate all Critical and High findings.

## Expected Result

Current simulated compliance:

- 12 controls assessed
- 7 passed
- 5 failed
- 58.3% compliant

After successful remediation:

- 12 passed
- 0 failed
- 100% compliant
  :::

### Verify it

Run:

```bash
cat gap-analysis.md
```
