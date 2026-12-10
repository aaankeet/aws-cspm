# Deploy AWS Config
resource "aws_config_configuration_recorder" "recorder" {
  name     = "${var.project_name}-config-recorder"
  role_arn = aws_iam_role.config_role.arn

  recording_group {
    all_supported                 = false
    include_global_resource_types = false

    resource_types = [
      "AWS::S3::Bucket",
      "AWS::EC2::SecurityGroup",
      "AWS::EC2::Volume",
      "AWS::IAM::User",
      "AWS::IAM::Role",
      "AWS::IAM::Policy",
      "AWS::CloudTrail::Trail"
    ]
  }

  depends_on = [aws_iam_role_policy_attachment.config_managed_policy]
}

resource "aws_config_delivery_channel" "channel" {
  name           = "${var.project_name}-delivery-channel"
  s3_bucket_name = aws_s3_bucket.s3_config_bucket.bucket

  snapshot_delivery_properties {
    delivery_frequency = "TwentyFour_Hours"
  }

  depends_on = [aws_config_configuration_recorder.recorder, aws_s3_bucket.s3_config_bucket]
}

resource "aws_config_configuration_recorder_status" "recorder_status" {
  name       = aws_config_configuration_recorder.recorder.name
  is_enabled = true

  depends_on = [aws_config_delivery_channel.channel]
}
