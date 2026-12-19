
resource "aws_config_conformance_pack" "security_baseline" {
  name = "${var.project_name}-security-baseline"

  template_body = <<-YAML
Resources:

  S3BucketServerSideEncryption:
    Type: AWS::Config::ConfigRule
    Properties:
      ConfigRuleName: cspm-pack-s3-bucket-encryption
      Description: Checks whether S3 buckets have default encryption enabled.
      Source:
        Owner: AWS
        SourceIdentifier: S3_BUCKET_SERVER_SIDE_ENCRYPTION_ENABLED

  EbsEncryptionByDefault:
    Type: AWS::Config::ConfigRule
    Properties:
      ConfigRuleName: cspm-pack-ebs-encryption-by-default
      Description: Checks whether EBS encryption is enabled by default.
      Source:
        Owner: AWS
        SourceIdentifier: EC2_EBS_ENCRYPTION_BY_DEFAULT

  MultiRegionCloudTrail:
    Type: AWS::Config::ConfigRule
    Properties:
      ConfigRuleName: cspm-pack-multi-region-cloudtrail
      Description: Checks whether a multi-Region CloudTrail is configured.
      Source:
        Owner: AWS
        SourceIdentifier: MULTI_REGION_CLOUD_TRAIL_ENABLED
  YAML

  depends_on = [
    aws_config_configuration_recorder_status.recorder_status
  ]
}
