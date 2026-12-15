# Dedicated S3 bucket for CSPM compliance testing.
resource "aws_s3_bucket" "compliance_test" {
  bucket = "${var.project_name}-test-bucket-ap-south-1"
}

# INTENTIONAL S3 MISCONFIGURATION FOR TESTING:
# All bucket-level Block Public Access settings are disabled (For testing only).
# Account-level Block Public Access must be enabled.
resource "aws_s3_bucket_public_access_block" "compliance_test" {
  bucket = aws_s3_bucket.compliance_test.id

  block_public_acls       = false
  ignore_public_acls      = false
  block_public_policy     = false
  restrict_public_buckets = false
}

# Enforce bucket-owner ownership and disable ACL-based access.
resource "aws_s3_bucket_ownership_controls" "compliance_test" {
  bucket = aws_s3_bucket.compliance_test.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# Enable encryption at rest.
resource "aws_s3_bucket_server_side_encryption_configuration" "compliance_test" {
  bucket = aws_s3_bucket.compliance_test.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
