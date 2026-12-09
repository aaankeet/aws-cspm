# Deploy AWS Config
resource "aws_config_configuration_recorder" "recorder" {
  name     = "${var.project_name}-config-recorder"
  role_arn = aws_iam_role.config_role.arn
}

resource "aws_config_delivery_channel" "channel" {
  s3_bucket_name = aws_s3_bucket.s3_config_bucket.bucket
  depends_on     = [aws_config_configuration_recorder.recorder]
}
