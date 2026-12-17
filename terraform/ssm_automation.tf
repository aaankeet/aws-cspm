# IAM role assumed by the Systems Manager Automation
resource "aws_iam_role" "s3_bpa_automation" {
  name = "${var.project_name}-s3-bpa-automation-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ssm.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

# Permission to enable BlockPublicAccess setting on Dedicated S3 bucket.
resource "aws_iam_role_policy" "s3_bpa_automation" {
  name = "${var.project_name}-s3-bpa-automation-policy"
  role = aws_iam_role.s3_bpa_automation.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = [
        "s3:GetBucketPublicAccessBlock",
        "s3:PutBucketPublicAccessBlock"
      ]
      Resource = aws_s3_bucket.compliance_test.arn
    }]
  })
}

# Custome SSM Automation Runbook for remediation
resource "aws_ssm_document" "s3_bpa_remediation" {
  name            = "${var.project_name}-EnforceS3BucketPublicAccessBlock"
  document_type   = "Automation"
  document_format = "YAML"

  content = <<-DOC
  description: Enforce and verify S3 bucket level Block Public Access settings.
  schemaVersion: '0.3'

  assumeRole: '{{ AutomationAssumeRole }}'

  parameters:
    BucketName:
      type: String
      description: Detected S3 test bucket to remediate.
      allowedValues:
        - cspm-compliance-automation-test-bucket-ap-south-1

    AutomationAssumeRole:
      type: String
      description: ARN of the IAM role to assume for remediation.

  mainSteps:
    - name: EnablePublicAccessBlock
      action: aws:executeAwsApi
      description: Enable all four S3 Block Public Access settings.
      inputs:
        Service: s3
        Api: PutPublicAccessBlock
        Bucket: '{{ BucketName }}'
        PublicAccessBlockConfiguration:
          BlockPublicAcls: true
          IgnorePublicAcls: true
          BlockPublicPolicy: true
          RestrictPublicBuckets: true

    - name: VerifyBlockPublicAcls
      action: aws:assertAwsResourceProperty
      description: Verfiy that public ACLs are blocked.
      inputs:
        Service: s3
        Api: GetPublicAccessBlock
        Bucket: '{{ BucketName }}'
        PropertySelector: $.PublicAccessBlockConfiguration.BlockPublicAcls
        DesiredValues:
          - 'True'

    - name: VerifyIgnorePublicAcls
      action: aws:assertAwsResourceProperty
      description: Verify that public ACLs are ignored.
      inputs:
        Service: s3
        Api: GetPublicAccessBlock
        Bucket: '{{ BucketName }}'
        PropertySelector: $.PublicAccessBlockConfiguration.IgnorePublicAcls
        DesiredValues:
          - 'True'

    - name: VerifyBlockPublicPolicy
      action: aws:assertAwsResourceProperty
      description: Verify that public bucket policies are blocked.
      inputs:
        Service: s3
        Api: GetPublicAccessBlock
        Bucket: '{{ BucketName }}'
        PropertySelector: $.PublicAccessBlockConfiguration.BlockPublicPolicy
        DesiredValues:
          - 'True'

    - name: VerifyRestrictPublicBuckets
      action: aws:assertAwsResourceProperty
      description: Verify that public bucket access is restricted.
      inputs:
        Service: s3
        Api: GetPublicAccessBlock
        Bucket: '{{ BucketName }}'
        PropertySelector: $.PublicAccessBlockConfiguration.RestrictPublicBuckets
        DesiredValues:
          - 'True'
  DOC
}
