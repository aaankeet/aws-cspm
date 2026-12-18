/*
Detects whether the test S3 bucket has all four
bucket-level Block Public Access settings enabled.
*/
resource "aws_config_config_rule" "s3_bucket_public_access" {
  name        = "${var.project_name}-s3-bucket-public-access"
  description = "Checks bucket-level S3 Block Public Access settings on the dedicated test bucket."

  source {
    owner             = "AWS"
    source_identifier = "S3_BUCKET_LEVEL_PUBLIC_ACCESS_PROHIBITED"
  }

  scope {
    compliance_resource_id    = aws_s3_bucket.compliance_test.bucket
    compliance_resource_types = ["AWS::S3::Bucket"]
  }

  depends_on = [aws_config_configuration_recorder_status.recorder_status]
}

# Connect the config rule to our custom SSM Automation Runbook.
# Wherever our rule detects S3 mis-config it will trigger SSM Document to remediate.
resource "aws_config_remediation_configuration" "s3_bucket_public_access" {
  config_rule_name = aws_config_config_rule.s3_bucket_public_access.name

  resource_type  = "AWS::S3::Bucket"
  target_type    = "SSM_DOCUMENT"
  target_id      = aws_ssm_document.s3_bpa_remediation.name
  target_version = aws_ssm_document.s3_bpa_remediation.latest_version

  # Supply the execution role to the Runbook(SSM Document).
  parameter {
    name         = "AutomationAssumeRole"
    static_value = aws_iam_role.s3_bpa_automation.arn
  }

  # Config supplies the noncompliant bucket's resource ID.
  parameter {
    name           = "BucketName"
    resource_value = "RESOURCE_ID"
  }

  # Enable automatic remediation for this narrowly scoped rule.
  automatic                  = true
  maximum_automatic_attempts = 3
  retry_attempt_seconds      = 60
}
