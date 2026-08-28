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