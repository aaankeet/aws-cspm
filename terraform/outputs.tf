output "config_bucket_name" {
  description = "S3 bucket used by AWS Config"
  value       = aws_s3_bucket.s3_config_bucket.bucket
}

output "config_role_arn" {
  description = "AWS Config service IAM role"
  value       = aws_iam_role.config_role.arn
}

output "config_recorder_name" {
  description = "AWS Config recorder name"
  value       = aws_config_configuration_recorder.recorder.name
}

output "aws_region" {
  description = "Deployment Region"
  value       = var.region
}

output "aws_account_id" {
  description = "AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "s3_bpa_automation_role_arn" {
  description = "IAM role assumed by the S3 BPA remediation runbook."
  value       = aws_iam_role.s3_bpa_automation.arn
}

output "s3_bpa_remediation_document_name" {
  description = "Custom SSM Automation document name."
  value       = aws_ssm_document.s3_bpa_remediation.name
}

output "comformance_pack_name" {
  description = "Custom Conformance Pack name"
  value = aws_config_conformance_pack.security_baseline.name
}
