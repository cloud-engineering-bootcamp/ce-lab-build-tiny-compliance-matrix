# Lab M8.09 - Build Tiny Compliance Matrix

A small CIS AWS Foundations Benchmark compliance assessment that maps controls to AWS implementations, associates controls with audit evidence, identifies security gaps, prioritizes remediation, and generates an automated compliance report.

## Lab Summary

**Benchmark:** CIS AWS Foundations Benchmark v1.4.0
**Region:** `us-east-1`
**Controls Assessed:** 12
**Passed:** 7
**Failed:** 5
**Compliance Score:** 58.3%

---

## Environment Note

AWS Security Hub could not be enabled in the lab account because the account uses the AWS **Free account plan**.

The Security Hub API returned:

```text
SubscriptionRequiredException: The AWS Access Key Id needs a subscription for the service
```

For that reason, the Security Hub findings and related configuration artifacts in this repository are **simulated for educational purposes**.

The simulation is explicitly labelled and follows the intended Security Hub workflow for:

- CIS control mapping
- Evidence collection
- Compliance assessment
- Gap analysis
- Remediation prioritization
- Automated reporting

The simulated results must not be interpreted as findings from a production AWS account.

---

## Repository Structure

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

# Compliance Results

| Status           | Count |
| ---------------- | ----: |
| Compliant        |     7 |
| Non-Compliant    |     5 |
| Total            |    12 |
| Compliance Score | 58.3% |

## Failed Controls

| CIS ID | AWS Control  | Severity | Priority | Finding                                               |
| ------ | ------------ | -------- | -------- | ----------------------------------------------------- |
| 1.5    | IAM.9        | Critical | Critical | Root account MFA is not enabled                       |
| 5.1    | EC2.21       | High     | Critical | SSH/RDP exposed to the internet through a Network ACL |
| 3.2    | CloudTrail.4 | Medium   | High     | CloudTrail log file validation is disabled            |
| 4.3    | CloudWatch.1 | Medium   | High     | Root-user activity alarm is missing                   |
| 5.3    | EC2.2        | High     | High     | Default security group allows traffic                 |

See [`gap-analysis.md`](./gap-analysis.md) for the detailed security risks and remediation plan.

---

# Usage

## 1. Generate and Validate Evidence

Make the evidence collection script executable:

```bash
chmod +x collect-evidence.sh
```

Run:

```bash
./collect-evidence.sh
```

The evidence artifacts are written to:

```text
audit-evidence/
```

The script also validates the generated JSON files.

![Evidence collection](screenshots/evidence-collection.png)

---

## 2. Review the Compliance Matrix

The compliance matrix is stored in:

```text
compliance-matrix.md
```

Review it with:

```bash
cat compliance-matrix.md
```

The matrix contains 12 CIS controls and maps:

- CIS ID
- AWS control
- Requirement
- Implementation
- Evidence
- Status
- Owner
- Priority

![Compliance matrix](screenshots/compliance-matrix.png)

---

## 3. Review Failed Findings

A compact local parser was used to display the simulated failed findings in a Security Hub-style format.

![Failed findings](screenshots/get-findings.png)

The five failed controls are:

- CIS 1.5 / IAM.9
- CIS 3.2 / CloudTrail.4
- CIS 4.3 / CloudWatch.1
- CIS 5.3 / EC2.2
- CIS 5.1 / EC2.21

---

## 4. Review the Gap Analysis

The detailed gap analysis is stored in:

```text
gap-analysis.md
```

It includes:

- Affected resource
- Risk
- Potential impact
- Remediation
- Owner
- Priority
- Target timeline
- Validation method

![Gap analysis](screenshots/gap-analysis.png)

---

## 5. Generate the Compliance CSV

Run:

```bash
python3 generate-compliance-report.py
```

Expected summary:

```text
CIS COMPLIANCE REPORT GENERATED

Input file       : audit-evidence/securityhub-findings.json
Output file      : compliance-report.csv
Total controls   : 12
Passed           : 7
Failed           : 5
Compliance score : 58.3%
Simulation       : YES
```

![Compliance report generator](screenshots/generate-compliance-report.png)

---

## 6. Review the Generated CSV

Run:

```bash
column -s, -t compliance-report.csv
```

The report includes:

- CIS Control
- AWS Security Hub Control
- Control
- Status
- Resource
- Severity
- Owner
- Priority
- Evidence
- Simulation

![Compliance CSV](screenshots/compliance-report-csv.png)

---

# Evidence Mapping

| Control Area          | Evidence                                     |
| --------------------- | -------------------------------------------- |
| IAM Credentials       | `audit-evidence/iam-credential-report.csv` |
| Root MFA              | `audit-evidence/iam-account-summary.json`  |
| IAM Policies          | `audit-evidence/iam-policy-summary.json`   |
| CloudTrail            | `audit-evidence/cloudtrail-config.json`    |
| CloudWatch            | `audit-evidence/cloudwatch-alarms.json`    |
| Security Groups       | `audit-evidence/security-groups.json`      |
| Network ACLs          | `audit-evidence/network-acls.json`         |
| EBS Encryption        | `audit-evidence/ebs-encryption.json`       |
| S3 Transport Security | `audit-evidence/s3-bucket-policy.json`     |
| AWS Config            | `audit-evidence/config-compliance.json`    |
| CIS Findings          | `audit-evidence/securityhub-findings.json` |

---

# Remediation Priority

## Critical

1. Enable root-account MFA.
2. Remove unrestricted SSH and RDP access.

## High

3. Enable CloudTrail log file validation.
4. Configure root-user activity monitoring and alerting.
5. Restrict the default security group.

---

# Validation

Validate JSON:

```bash
python3 -m json.tool audit-evidence/securityhub-findings.json > /dev/null \
  && echo "JSON validation: OK"
```

Count controls:

```bash
grep -E '^\| [0-9]' compliance-matrix.md | wc -l
```

Expected:

```text
12
```

Count failed rows:

```bash
grep -c ',FAILED,' compliance-report.csv
```

Expected:

```text
5
```

Count passed rows:

```bash
grep -c ',PASSED,' compliance-report.csv
```

Expected:

```text
7
```

---

# Submission Checklist

- [X] `compliance-matrix.md` with 10+ CIS controls
- [X] 12 controls assessed
- [X] `gap-analysis.md` with risk priorities
- [X] Audit evidence folder
- [X] Automated evidence collection script
- [X] Automated compliance report generator
- [X] `compliance-report.csv`
- [X] `SOLUTION.md`
- [X] Screenshot evidence
- [X] Simulation limitation clearly documented

---

## Detailed Walkthrough

See [`SOLUTION.md`](./SOLUTION.md) for the full implementation, evidence interpretation, remediation plan, and verification steps.
