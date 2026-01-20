# Lab M8.09 - Build Tiny Compliance Matrix

**Repository:** [https://github.com/cloud-engineering-bootcamp/ce-lab-build-tiny-compliance-matrix](https://github.com/cloud-engineering-bootcamp/ce-lab-build-tiny-compliance-matrix)

**Activity Type:** Individual  
**Estimated Time:** 60 minutes

## Learning Objectives

- [ ] Map CIS Benchmark controls to AWS resources
- [ ] Build a compliance matrix
- [ ] Collect evidence for audit preparation
- [ ] Prioritize remediation based on risk

## Prerequisites

- [ ] AWS account with Security Hub enabled
- [ ] Completed Module 8 Lesson 9

## Task

Create a compliance matrix mapping CIS Benchmark controls to your AWS implementation, collect evidence, and identify gaps.

## Step-by-Step Instructions

### Step 1: Extract CIS Requirements from Security Hub

```bash
# Get CIS findings
aws securityhub get-findings \
  --filters '{"ProductName": [{"Value": "Security Hub", "Comparison": "EQUALS"}], "ComplianceStatus": [{"Value": "FAILED", "Comparison": "EQUALS"}]}' \
  --query 'Findings[*].[Title,Severity.Label,Resources[0].Id]' \
  --output table
```

### Step 2: Create Compliance Matrix Template

Create `compliance-matrix.md`:

```markdown
# CIS AWS Foundations Benchmark Compliance Matrix

| ID | Control | Implementation | Evidence | Status | Owner | Priority |
|----|---------|----------------|----------|--------|-------|----------|
| 1.4 | No root user access key | Root account has no access keys | IAM Credential Report | ✅ Compliant | Security | - |
| 1.5 | MFA enabled for root user | Hardware MFA configured | IAM Account Summary | ✅ Compliant | Security | - |
| 3.1 | CloudTrail enabled in all regions | Multi-region trail active | CloudTrail config export | ✅ Compliant | Platform | - |
| 3.2 | CloudTrail log file validation enabled | Log validation active | CloudTrail config | ✅ Compliant | Platform | - |
| 4.1 | CloudWatch alarm for unauthorized API calls | Metric filter + SNS alarm | CloudWatch config | ⚠️ TODO | Platform | High |
| 5.1 | No security groups allow SSH from 0.0.0.0/0 | Config rule active | Config compliance report | ❌ 3 violations | DevOps | Critical |
| 5.2 | No security groups allow RDP from 0.0.0.0/0 | Config rule active | Config compliance report | ✅ Compliant | DevOps | - |
```

### Step 3: Collect Evidence

**Automate evidence collection:**

```bash
#!/bin/bash
# collect-evidence.sh

EVIDENCE_DIR="audit-evidence-$(date +%Y-%m-%d)"
mkdir -p "$EVIDENCE_DIR"

# IAM Credential Report
aws iam generate-credential-report
sleep 3
aws iam get-credential-report --query 'Content' --output text | base64 --decode > "$EVIDENCE_DIR/iam-credential-report.csv"

# CloudTrail Configuration
aws cloudtrail describe-trails > "$EVIDENCE_DIR/cloudtrail-config.json"

# Security Hub Findings
aws securityhub get-findings --max-results 100 > "$EVIDENCE_DIR/securityhub-findings.json"

# Config Compliance
aws configservice describe-compliance-by-config-rule > "$EVIDENCE_DIR/config-compliance.json"

echo "Evidence collected in $EVIDENCE_DIR"
```

### Step 4: Identify Gaps and Prioritize

Create `gap-analysis.md`:

```markdown
# Compliance Gap Analysis

## Critical Gaps (Immediate Action)
1. **[CIS 5.1] Security groups allow SSH from 0.0.0.0/0**
   - Resources: sg-abc123, sg-def456, sg-ghi789
   - Risk: Brute force attacks, unauthorized access
   - Remediation: Restrict to corporate VPN (203.0.113.0/24)
   - Timeline: 1 day

## High Priority Gaps
2. **[CIS 4.1] No CloudWatch alarm for unauthorized API calls**
   - Risk: Delayed detection of security incidents
   - Remediation: Create metric filter + SNS alarm
   - Timeline: 2 days

## Medium Priority Gaps
3. **[CIS 2.1.1] Some S3 buckets not encrypted**
   - Resources: my-logs-bucket, test-bucket
   - Risk: Data exposure if misconfigured
   - Remediation: Enable default encryption
   - Timeline: 1 week

## Remediation Plan
- Week 1: Address critical gaps (CIS 5.1)
- Week 2: Address high priority gaps (CIS 4.1)
- Week 3-4: Address medium priority gaps

## Resources Required
- Platform team: 2 days (CloudWatch alarms)
- DevOps team: 1 day (security group review)
- Security team: 1 day (validation)
```

### Step 5: Automate Compliance Reporting

```python
# generate-compliance-report.py
import boto3
import csv
from datetime import datetime

securityhub = boto3.client('securityhub')
config = boto3.client('config')

# Get Security Hub compliance score
findings = securityhub.get_findings(
    Filters={'ComplianceStatus': [{'Value': 'FAILED', 'Comparison': 'EQUALS'}]}
)

# Generate CSV report
with open(f'compliance-report-{datetime.now().strftime("%Y-%m-%d")}.csv', 'w') as f:
    writer = csv.writer(f)
    writer.writerow(['Control', 'Status', 'Resource', 'Severity'])
    
    for finding in findings['Findings']:
        writer.writerow([
            finding['Title'],
            finding['Compliance']['Status'],
            finding['Resources'][0]['Id'],
            finding['Severity']['Label']
        ])

print("Compliance report generated")
```

## Submission

- `compliance-matrix.md` with at least 10 controls
- `gap-analysis.md` with priorities
- Evidence folder with collected artifacts
- `compliance-report.csv`

## Verification Checklist

- [ ] Matrix includes 10+ CIS controls
- [ ] Evidence collected for each control
- [ ] Gaps identified and prioritized
- [ ] Automated evidence collection script

**Good luck! 🔒**
