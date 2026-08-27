# Lab M8.09 - Build Tiny Compliance Matrix

## Solution

**Repository:** `ce-lab-build-tiny-compliance-matrix`
**Activity Type:** Individual
**Benchmark Used:** CIS AWS Foundations Benchmark v1.4.0
**Region:** `us-east-1`

---

## 1. Objective

The purpose of this lab is to build a small compliance assessment that maps CIS AWS Foundations Benchmark controls to AWS resources, collects supporting evidence, identifies compliance gaps, prioritizes remediation, and generates an automated compliance report.

The completed solution demonstrates:

- Mapping CIS controls to AWS Security Hub control IDs
- Building a compliance matrix with more than 10 controls
- Collecting audit evidence
- Identifying compliant and non-compliant controls
- Prioritizing findings by risk
- Assigning remediation owners and timelines
- Automating compliance reporting in CSV format

---

## 2. Lab Environment Limitation

AWS Security Hub could not be enabled in the AWS account used for this lab because the account is on the AWS **Free account plan**.

The account returned:

```text
SubscriptionRequiredException: The AWS Access Key Id needs a subscription for the service
```

The account plan was confirmed with:

```bash
aws freetier get-account-plan-state
```

which reported an active `FREE` account plan.

Because Security Hub was unavailable, Security Hub findings and associated configuration evidence were **simulated for educational purposes**. The simulation follows the same control mapping, evidence structure, gap-analysis process, and reporting workflow that would be used in a Security Hub-enabled AWS environment.

The simulated status is clearly recorded in the evidence and generated report.

---

## 3. Project Structure

The completed repository contains:

```text
.
├── README.md
├── SOLUTION.md
├── collect-evidence.sh
├── compliance-matrix.md
├── gap-analysis.md
├── generate-compliance-report.py
├── compliance-report.csv
└── audit-evidence/
    ├── README.md
    ├── cloudtrail-config.json
    ├── cloudwatch-alarms.json
    ├── config-compliance.json
    ├── ebs-encryption.json
    ├── iam-account-summary.json
    ├── iam-credential-report.csv
    ├── iam-policy-summary.json
    ├── network-acls.json
    ├── s3-bucket-policy.json
    ├── security-groups.json
    └── securityhub-findings.json
```

---

# 4. Step 1 - Prepare Simulated CIS Findings

A simulated Security Hub findings file was created at:

```text
audit-evidence/securityhub-findings.json
```

The file contains 12 CIS-related controls represented in a Security Hub-style JSON structure.

The assessment contains:

- **12 total controls**
- **7 passed controls**
- **5 failed controls**
- **58.3% compliance score**

The failed controls were extracted from the local simulated findings file and displayed in a Security Hub-style table.

![Simulated failed CIS findings](screenshots/get-findings.png)

### Failed Controls

| CIS ID | AWS Control  | Severity | Finding                                                |
| ------ | ------------ | -------- | ------------------------------------------------------ |
| 1.5    | IAM.9        | Critical | MFA should be enabled for the root user                |
| 3.2    | CloudTrail.4 | Medium   | CloudTrail log file validation should be enabled       |
| 4.3    | CloudWatch.1 | Medium   | Root-user activity metric filter and alarm are missing |
| 5.3    | EC2.2        | High     | Default security group allows traffic                  |
| 5.1    | EC2.21       | High     | Network ACL exposes SSH/RDP to the internet            |

This step demonstrates the same information that would normally be retrieved from:

```bash
aws securityhub get-findings
```

in a Security Hub-enabled environment.

---

# 5. Step 2 - Build the Compliance Matrix

The compliance matrix was created in:

```text
compliance-matrix.md
```

The matrix maps each CIS requirement to:

- AWS Security Hub control ID
- Control requirement
- AWS implementation
- Evidence file
- Compliance status
- Owner
- Priority

The completed matrix contains 12 controls, exceeding the lab requirement of at least 10.

![Compliance matrix](screenshots/compliance-matrix.png)

## Controls Assessed

| CIS ID | AWS Control  | Result        | Priority if Failed |
| ------ | ------------ | ------------- | ------------------ |
| 1.4    | IAM.4        | Compliant     | -                  |
| 1.5    | IAM.9        | Non-Compliant | Critical           |
| 1.10   | IAM.5        | Compliant     | -                  |
| 1.14   | IAM.3        | Compliant     | -                  |
| 1.16   | IAM.1        | Compliant     | -                  |
| 2.1.2  | S3.5         | Compliant     | -                  |
| 2.2.1  | EC2.7        | Compliant     | -                  |
| 3.1    | CloudTrail.1 | Compliant     | -                  |
| 3.2    | CloudTrail.4 | Non-Compliant | High               |
| 4.3    | CloudWatch.1 | Non-Compliant | High               |
| 5.1    | EC2.21       | Non-Compliant | Critical           |
| 5.3    | EC2.2        | Non-Compliant | High               |

The matrix can be verified with:

```bash
grep -E '^\| [0-9]' compliance-matrix.md
```

---

# 6. Step 3 - Collect Audit Evidence

Evidence collection was automated using:

```text
collect-evidence.sh
```

The script creates the audit evidence files and validates all generated JSON evidence using Python's JSON parser.

The evidence collection script was executed with:

```bash
./collect-evidence.sh
```

The terminal output confirmed successful validation of the evidence artifacts.

![Automated evidence collection](screenshots/evidence-collection.png)

## Evidence Files

| Evidence                      | Purpose                                         |
| ----------------------------- | ----------------------------------------------- |
| `iam-credential-report.csv` | Root access keys, IAM user MFA and key rotation |
| `iam-account-summary.json`  | Root MFA state                                  |
| `iam-policy-summary.json`   | IAM least-privilege evidence                    |
| `cloudtrail-config.json`    | Multi-Region CloudTrail and log validation      |
| `cloudwatch-alarms.json`    | Root-user activity alarm configuration          |
| `security-groups.json`      | Default security group rules                    |
| `network-acls.json`         | Administrative port exposure                    |
| `ebs-encryption.json`       | EBS encryption-by-default configuration         |
| `s3-bucket-policy.json`     | S3 SSL enforcement                              |
| `config-compliance.json`    | Simulated AWS Config compliance results         |
| `securityhub-findings.json` | Simulated Security Hub findings                 |

---

# 7. Compact Evidence Summary

The simulated findings were parsed locally to produce a concise control summary showing the CIS ID, AWS control ID, status, and control title.

![Compact evidence summary](screenshots/compact-evidence-summary.png)

The output confirms that the simulated dataset contains both passing and failing controls across IAM, CloudTrail, CloudWatch, EC2, EBS, and S3.

---

# 8. Step 4 - Identify and Prioritize Gaps

The compliance gap analysis was created in:

```text
gap-analysis.md
```

The file documents:

- Failed control
- Affected resource
- Security risk
- Potential impact
- Remediation action
- Owner
- Priority
- Target timeline
- Validation approach

The five identified gaps were confirmed from the Markdown file.

![Gap analysis controls](screenshots/gap-analysis.png)

## Critical Priority Gaps

### CIS 1.5 / IAM.9 - Root Account MFA Not Enabled

**Risk:**
The AWS root account has full administrative control. Compromise of root credentials without MFA could result in full account takeover.

**Remediation:**
Enable MFA for the AWS root user.

**Owner:** Security Team
**Priority:** Critical
**Timeline:** Within 1 day

### CIS 5.1 / EC2.21 - SSH and RDP Exposed Through Network ACL

**Risk:**
Allowing ports 22 and 3389 from `0.0.0.0/0` creates unnecessary exposure to brute-force attacks and remote exploitation.

**Remediation:**
Remove unrestricted rules and restrict administrative access to approved sources such as a VPN, bastion host, Systems Manager Session Manager, or trusted CIDR blocks.

**Owner:** DevOps Team
**Priority:** Critical
**Timeline:** Within 1 day

## High Priority Gaps

### CIS 3.2 / CloudTrail.4 - Log File Validation Disabled

**Risk:**
CloudTrail log integrity and forensic reliability are weakened.

**Remediation:**
Enable CloudTrail log file validation.

**Owner:** Platform Team
**Priority:** High
**Timeline:** Within 2 days

### CIS 4.3 / CloudWatch.1 - Missing Root Activity Alarm

**Risk:**
Highly privileged root-user activity may not be detected promptly.

**Remediation:**
Configure a CloudWatch metric filter, CloudWatch alarm, and SNS notification.

**Owner:** Platform Team
**Priority:** High
**Timeline:** Within 2 days

### CIS 5.3 / EC2.2 - Default Security Group Allows Traffic

**Risk:**
Permissive default rules may result in unintended network communication and lateral movement.

**Remediation:**
Remove default group permissions and use dedicated least-privilege security groups.

**Owner:** DevOps Team
**Priority:** High
**Timeline:** Within 3 days

---

# 9. Remediation Plan

## Day 1

- Enable root-account MFA.
- Remove unrestricted SSH and RDP access.
- Confirm that approved administrative access remains available.

## Days 2-3

- Enable CloudTrail log file validation.
- Configure root-user activity monitoring.
- Create CloudWatch metric filters, alarms, and SNS notifications.
- Restrict the default security group.

## End of Week 1

- Re-run the assessment.
- Validate remediated controls.
- Update the compliance matrix.
- Archive updated evidence.

## Weeks 2-4

- Expand the assessment to additional CIS controls.
- Review remaining medium and low risks.
- Establish periodic compliance reporting.

---

# 10. Step 5 - Automate Compliance Reporting

Compliance reporting was automated using:

```text
generate-compliance-report.py
```

The script reads:

```text
audit-evidence/securityhub-findings.json
```

and generates:

```text
compliance-report.csv
```

The script was executed with:

```bash
python3 generate-compliance-report.py
```

The successful execution produced the following results:

- Total controls: **12**
- Passed: **7**
- Failed: **5**
- Compliance score: **58.3%**
- Simulation: **YES**

![Compliance report generator](screenshots/generate-compliance-report.png)

---

# 11. Generated CSV Report

The generated CSV contains:

- CIS Control
- AWS Security Hub Control
- Control title
- Status
- Resource
- Severity
- Owner
- Priority
- Evidence
- Simulation flag

The report was reviewed in the terminal using:

```bash
column -s, -t compliance-report.csv
```

![Generated compliance CSV](screenshots/compliance-report-csv.png)

The CSV confirms that all 12 selected controls are represented in the automated report.

---

# 12. Compliance Score

The compliance score is calculated as:

```text
Passed controls / Total controls × 100
```

Therefore:

```text
7 / 12 × 100 = 58.3%
```

## Current State

| Metric           | Result |
| ---------------- | -----: |
| Total Controls   |     12 |
| Passed           |      7 |
| Failed           |      5 |
| Compliance Score |  58.3% |

## Expected Post-Remediation State

If all five identified gaps are successfully remediated:

| Metric           | Expected Result |
| ---------------- | --------------: |
| Total Controls   |              12 |
| Passed           |              12 |
| Failed           |               0 |
| Compliance Score |            100% |

---

# 13. Validation Commands

Validate the findings JSON:

```bash
python3 -m json.tool audit-evidence/securityhub-findings.json > /dev/null \
  && echo "JSON validation: OK"
```

Count matrix controls:

```bash
grep -E '^\| [0-9]' compliance-matrix.md | wc -l
```

Expected:

```text
12
```

Count CSV rows:

```bash
wc -l compliance-report.csv
```

Expected:

```text
13 compliance-report.csv
```

This represents one header row plus 12 control rows.

Count failed findings:

```bash
grep -c ',FAILED,' compliance-report.csv
```

Expected:

```text
5
```

Count passed findings:

```bash
grep -c ',PASSED,' compliance-report.csv
```

Expected:

```text
7
```

---

# 14. Verification Checklist

- [X] Matrix includes at least 10 CIS controls
- [X] 12 controls included in the matrix
- [X] Evidence collected for each selected control
- [X] Audit evidence stored in a dedicated folder
- [X] Gaps identified
- [X] Gaps prioritized by risk
- [X] Owners assigned
- [X] Remediation timelines defined
- [X] Automated evidence collection script implemented
- [X] Compliance reporting script implemented
- [X] `compliance-report.csv` generated
- [X] Simulation status clearly documented
- [X] Screenshots captured for verification

---

# 15. Conclusion

This lab demonstrates a complete small-scale CIS compliance workflow.

The solution successfully:

1. Maps CIS AWS Foundations Benchmark controls to AWS control IDs.
2. Associates each control with implementation evidence.
3. Assesses 12 controls and calculates a 58.3% compliance score.
4. Identifies five compliance gaps.
5. Prioritizes two findings as Critical and three as High.
6. Defines owners, remediation actions, and timelines.
7. Automates evidence generation and validation.
8. Generates an automated CSV compliance report.

AWS Security Hub itself was unavailable because the lab account is on the AWS Free account plan. Instead of presenting fabricated AWS output as real evidence, the assessment was completed using an explicitly labelled simulated dataset that reproduces the intended Security Hub compliance workflow for educational purposes.
