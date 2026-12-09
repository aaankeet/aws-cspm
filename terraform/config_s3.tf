# S3 bucket to store AWS Config configuration history
resource "aws_s3_bucket" "s3_config_bucket" {
  bucket        = "${var.project_name}-s3-config-bucket"
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.s3_config_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  restrict_public_buckets = true
  ignore_public_acls      = true

  depends_on = [aws_s3_bucket.s3_config_bucket]
}
