#!/bin/bash

set -euo pipefail

EVIDENCE_DIR="audit-evidence"

mkdir -p "$EVIDENCE_DIR"

echo "=================================================="
echo " CIS Compliance Evidence Collection"
echo " MODE: SIMULATED LAB ENVIRONMENT"
echo "=================================================="

# -------------------------------------------------
# IAM Credential Report
# CIS 1.4, 1.5, 1.10, 1.14
# -------------------------------------------------

cat > "$EVIDENCE_DIR/iam-credential-report.csv" <<'DATA'
user,arn,user_creation_time,password_enabled,password_last_used,password_last_changed,password_next_rotation,mfa_active,access_key_1_active,access_key_1_last_rotated,access_key_2_active
<root_account>,arn:aws:iam::123456789012:root,2026-01-01T00:00:00+00:00,true,2026-08-01T10:00:00+00:00,not_supported,not_supported,false,false,N/A,false
lab-admin,arn:aws:iam::123456789012:user/lab-admin,2026-07-01T10:00:00+00:00,true,2026-08-20T09:15:00+00:00,2026-07-01T10:00:00+00:00,N/A,true,true,2026-08-01T10:00:00+00:00,false
DATA

# -------------------------------------------------
# IAM Account Summary
# Root MFA intentionally disabled for CIS 1.5 gap
# -------------------------------------------------

cat > "$EVIDENCE_DIR/iam-account-summary.json" <<'DATA'
{
  "Simulation": true,
  "SummaryMap": {
    "Users": 1,
    "Groups": 1,
    "Roles": 4,
    "Policies": 5,
    "MFADevices": 1,
    "AccountMFAEnabled": 0,
    "AccessKeysPerUserQuota": 2,
    "AccountAccessKeysPresent": 0
  }
}
DATA

# -------------------------------------------------
# IAM Policy Evidence
# CIS 1.16
# No custom wildcard administrator policy
# -------------------------------------------------

cat > "$EVIDENCE_DIR/iam-policy-summary.json" <<'DATA'
{
  "Simulation": true,
  "Policies": [
    {
      "PolicyName": "ApplicationPolicy",
      "Effect": "Allow",
      "Actions": [
        "s3:GetObject",
        "s3:PutObject",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      "Resource": [
        "arn:aws:s3:::compliance-lab-logs/*"
      ],
      "FullAdministrativePrivileges": false
    }
  ]
}
DATA

# -------------------------------------------------
# CloudTrail Evidence
# CIS 3.1 PASSED
# CIS 3.2 FAILED
# -------------------------------------------------

cat > "$EVIDENCE_DIR/cloudtrail-config.json" <<'DATA'
{
  "Simulation": true,
  "trailList": [
    {
      "Name": "security-audit-trail",
      "TrailARN": "arn:aws:cloudtrail:us-east-1:123456789012:trail/security-audit-trail",
      "S3BucketName": "compliance-lab-logs",
      "IncludeGlobalServiceEvents": true,
      "IsMultiRegionTrail": true,
      "HomeRegion": "us-east-1",
      "LogFileValidationEnabled": false
    }
  ]
}
DATA

# -------------------------------------------------
# CloudWatch Evidence
# CIS 4.3 FAILED
# No root-user activity alarm configured
# -------------------------------------------------

cat > "$EVIDENCE_DIR/cloudwatch-alarms.json" <<'DATA'
{
  "Simulation": true,
  "MetricAlarms": [],
  "Note": "No CloudWatch alarm exists for root user activity."
}
DATA

# -------------------------------------------------
# Security Group Evidence
# CIS 5.3 FAILED
# -------------------------------------------------

cat > "$EVIDENCE_DIR/security-groups.json" <<'DATA'
{
  "Simulation": true,
  "SecurityGroups": [
    {
      "GroupId": "sg-0123456789abcdef0",
      "GroupName": "default",
      "Description": "default VPC security group",
      "VpcId": "vpc-0123456789abcdef0",
      "IpPermissions": [
        {
          "IpProtocol": "-1",
          "UserIdGroupPairs": [
            {
              "GroupId": "sg-0123456789abcdef0"
            }
          ]
        }
      ],
      "IpPermissionsEgress": [
        {
          "IpProtocol": "-1",
          "IpRanges": [
            {
              "CidrIp": "0.0.0.0/0"
            }
          ]
        }
      ]
    }
  ]
}
DATA

# -------------------------------------------------
# Network ACL Evidence
# CIS 5.1 FAILED
# -------------------------------------------------

cat > "$EVIDENCE_DIR/network-acls.json" <<'DATA'
{
  "Simulation": true,
  "NetworkAcls": [
    {
      "NetworkAclId": "acl-0123456789abcdef0",
      "VpcId": "vpc-0123456789abcdef0",
      "Entries": [
        {
          "RuleNumber": 100,
          "Protocol": "6",
          "RuleAction": "allow",
          "Egress": false,
          "CidrBlock": "0.0.0.0/0",
          "PortRange": {
            "From": 22,
            "To": 22
          }
        },
        {
          "RuleNumber": 110,
          "Protocol": "6",
          "RuleAction": "allow",
          "Egress": false,
          "CidrBlock": "0.0.0.0/0",
          "PortRange": {
            "From": 3389,
            "To": 3389
          }
        }
      ]
    }
  ]
}
DATA

# -------------------------------------------------
# EBS Encryption Evidence
# CIS-related encryption control PASSED
# -------------------------------------------------

cat > "$EVIDENCE_DIR/ebs-encryption.json" <<'DATA'
{
  "Simulation": true,
  "EbsEncryptionByDefault": true
}
DATA

# -------------------------------------------------
# S3 SSL Evidence
# CIS 2.1.2 PASSED
# -------------------------------------------------

cat > "$EVIDENCE_DIR/s3-bucket-policy.json" <<'DATA'
{
  "Simulation": true,
  "Bucket": "compliance-lab-logs",
  "Policy": {
    "Version": "2012-10-17",
    "Statement": [
      {
        "Sid": "DenyInsecureTransport",
        "Effect": "Deny",
        "Principal": "*",
        "Action": "s3:*",
        "Resource": [
          "arn:aws:s3:::compliance-lab-logs",
          "arn:aws:s3:::compliance-lab-logs/*"
        ],
        "Condition": {
          "Bool": {
            "aws:SecureTransport": "false"
          }
        }
      }
    ]
  }
}
DATA

# -------------------------------------------------
# AWS Config Compliance Evidence
# -------------------------------------------------

cat > "$EVIDENCE_DIR/config-compliance.json" <<'DATA'
{
  "Simulation": true,
  "ComplianceByConfigRules": [
    {
      "ConfigRuleName": "cloudtrail-enabled",
      "Compliance": {
        "ComplianceType": "COMPLIANT"
      }
    },
    {
      "ConfigRuleName": "cloud-trail-log-file-validation-enabled",
      "Compliance": {
        "ComplianceType": "NON_COMPLIANT"
      }
    },
    {
      "ConfigRuleName": "vpc-default-security-group-closed",
      "Compliance": {
        "ComplianceType": "NON_COMPLIANT"
      }
    },
    {
      "ConfigRuleName": "restricted-ssh",
      "Compliance": {
        "ComplianceType": "NON_COMPLIANT"
      }
    }
  ]
}
DATA

# Security Hub findings were created separately in Stage 2.
if [ ! -f "$EVIDENCE_DIR/securityhub-findings.json" ]; then
    echo "ERROR: $EVIDENCE_DIR/securityhub-findings.json is missing."
    echo "Complete Stage 2 before running this script."
    exit 1
fi

# Validate JSON evidence files.
echo
echo "Validating JSON evidence..."

for file in "$EVIDENCE_DIR"/*.json; do
    python3 -m json.tool "$file" > /dev/null
    echo "[OK] $file"
done

echo
echo "=================================================="
echo " Evidence collection completed successfully"
echo "=================================================="
echo "Evidence directory: $EVIDENCE_DIR"
echo
ls -lh "$EVIDENCE_DIR"
