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