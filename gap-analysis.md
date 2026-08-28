# Compliance Gap Analysis

**Account:** 193281220051
**Framework:** CIS AWS Foundations Benchmark v1.4.0
**Assessment date:** 2026-08-28
**Source:** `compliance-matrix.md`, `compliance-report-2026-08-28.csv`, `audit-evidence-2026-08-28/`

## Prioritization method

Priority = f(severity, blast radius, effort to remediate, whether it blocks other evidence).

| Priority | Definition | Target timeline |
|----------|------------|-----------------|
| Critical | Failing control that blocks audit evidence for other controls, or CRITICAL severity | ≤ 1 day |
| High | Detective/preventive gap with real incident exposure | ≤ 1 week |
| Medium | Hardening gap, low immediate risk, needed for full compliance | ≤ 1 month |
| Low | Housekeeping / completeness | Next quarter |

---

## Critical Gaps (Immediate Action)

### 1. [CIS 3.5] AWS Config is not enabled
- **Finding:** `AWS Config should be enabled and use the service-linked role for resource recording` — FAILED, **CRITICAL**.
- **Evidence:** `config-compliance.json` returns no rules; `describe-compliance-by-config-rule` empty.
- **Blast radius:** Blocks evidence for CIS 5.2, 5.3, 5.4 and all future Config-rule conformance packs. Directly drags down the Security Hub score.
- **Risk:** No point-in-time or drift record of resource configuration; audit cannot demonstrate control effectiveness.
- **Remediation:**
  1. Enable AWS Config recorder in all regions with the service-linked role (`AWSServiceRoleForConfig`).
  2. Set delivery channel to a dedicated, encrypted, access-logged S3 bucket.
  3. Deploy the CIS conformance pack.
- **Effort:** Low (1–2 hrs, single Terraform module / `aws configservice` calls).
- **Owner:** Platform
- **Timeline:** 1 day

---

## High Priority Gaps (This Week)

### 2. [CIS 4.1] No log metric filter & alarm for unauthorized API calls
- **Finding:** FAILED, LOW severity — but highest detective value of the 4.x set.
- **Risk:** Delayed or missed detection of credential misuse / reconnaissance.
- **Remediation:** Metric filter `{ ($.errorCode = "*UnauthorizedOperation") || ($.errorCode = "AccessDenied*") }` on the CloudTrail log group → CloudWatch alarm → SNS topic with a subscribed security distribution list.
- **Effort:** Low — bundle with items 3, 4, 5 below.
- **Owner:** Platform
- **Timeline:** 1 week

### 3. [CIS 4.3] No log metric filter & alarm for root account usage
- **Risk:** Root login/API activity is the single highest-value signal; currently invisible.
- **Remediation:** Metric filter on `$.userIdentity.type = "Root"` (excluding service events) → alarm → SNS.
- **Owner:** Platform · **Timeline:** 1 week

### 4. [CIS 4.15] No alarm for console sign-in without MFA
- **Risk:** Undetected non-MFA console access; contradicts MFA-everywhere posture.
- **Remediation:** Metric filter on `$.eventName = "ConsoleLogin" && $.additionalEventData.MFAUsed != "Yes"` → alarm → SNS.
- **Owner:** Security · **Timeline:** 1 week

### 5. [CIS 1.14] Access keys not provably rotated within 90 days
- **Risk:** Long-lived credentials increase exposure window if leaked.
- **Remediation:** Confirm from `iam-credential-report.csv`; rotate any key older than 90 days; add a weekly automated check that fails CI on stale keys.
- **Owner:** Security · **Timeline:** 1 week

### 6. [CIS 5.2 / 5.3] SSH/RDP exposure to 0.0.0.0/0 — currently unverifiable
- **Risk:** Cannot confirm no security group exposes 22/3389 to the internet because Config is off (item 1).
- **Remediation:** After item 1, review Config rules `restricted-ssh` and `restricted-common-ports`; add SCP guardrail denying `0.0.0.0/0` on those ports.
- **Owner:** DevOps · **Timeline:** 1 week (starts after item 1)

### 7. [CIS 2.1.1] S3 default encryption not enforced/verified
- **Risk:** Objects could be stored unencrypted at rest.
- **Remediation:** Turn on account-level S3 default encryption; add SCP requiring `s3:x-amz-server-side-encryption`; verify via Config rule.
- **Owner:** Platform · **Timeline:** 1 week

---

## Medium Priority Gaps (This Month)

### 8. [CIS 4.4–4.10] Remaining change-monitoring metric filters & alarms
- Covers IAM policy changes (4.4), CloudTrail config changes (4.5), console auth failures (4.6), CMK disable/deletion (4.7), S3 bucket policy changes (4.8), AWS Config changes (4.9), security group changes (4.10).
- **Remediation:** Deploy all seven metric filters + alarms as one CloudFormation/Terraform module sharing a single SNS topic. Reuse the pattern from items 2–4.
- **Effort:** Low once the module exists; this is bulk work, not per-item design.
- **Owner:** Platform / Security · **Timeline:** 1 month

### 9. [CIS 1.6] Confirm hardware (not virtual) MFA on root
- **Remediation:** Attest device type from IAM Account Summary; if virtual, replace with a hardware token stored in the safe.
- **Owner:** Security · **Timeline:** 1 month

### 10. [CIS 1.8] IAM password policy not captured as evidence
- **Remediation:** Set/confirm min length ≥ 14 with complexity; add `get-account-password-policy` output to the evidence bundle and to `collect-evidence.sh`.
- **Owner:** Security · **Timeline:** 1 month

### 11. [CIS 3.6] CloudTrail S3 bucket access logging
- **Remediation:** Enable server access logging on the CloudTrail bucket to a separate log bucket; export config to evidence.
- **Owner:** Platform · **Timeline:** 1 month

### 12. [CIS 5.4] Default security groups not confirmed closed
- **Remediation:** Run/confirm Terraform module that removes all rules from every VPC default SG; verify with Config rule `vpc-default-security-group-closed`.
- **Owner:** DevOps · **Timeline:** 1 month

---

## Low Priority Gaps (Next Quarter)

### 13. [CIS 4.11–4.14] Network-plane change alarms
- NACL changes (4.11), network gateway changes (4.12), route table changes (4.13), VPC changes (4.14).
- Lower change frequency and lower incident value than the 4.x items above; fold into the item 8 module when convenient.
- **Owner:** DevOps · **Timeline:** Next quarter

---

## Remediation roadmap

| Week | Focus | Controls closed |
|------|-------|-----------------|
| Day 1 | Enable AWS Config + conformance pack | 3.5 |
| Week 1 | Ship shared SNS topic + first metric-filter module; rotate stale keys; S3 encryption enforcement | 4.1, 4.3, 4.15, 1.14, 2.1.1 |
| Week 1–2 | Post-Config security group review + SCP guardrails | 5.2, 5.3 |
| Weeks 2–4 | Bulk metric-filter module for change monitoring; root MFA + password policy evidence; bucket logging; default SG closure | 4.4–4.10, 1.6, 1.8, 3.6, 5.4 |
| Next quarter | Network-plane change alarms | 4.11–4.14 |

**Projected verified compliance after roadmap:** 27 / 28 ≈ 96% (1.6 pending hardware-token procurement).

## Notes for auditors

- All evidence timestamps are from the 2026-08-28 collection run (`collect-evidence.sh`).
- The 14 LOW-severity CloudWatch findings in `compliance-report-2026-08-28.csv` share a single root cause (no metric-filter module was ever deployed) and a single fix.
- Re-run `generate-compliance-report.py` after each remediation week to track score movement.
