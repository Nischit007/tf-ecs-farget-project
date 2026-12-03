locals {
  common_tags = merge(var.tags, {
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

# This bucket stores application objects without granting public access.
resource "aws_s3_bucket" "app" {
  bucket = var.bucket_name
  tags   = merge(local.common_tags, { Name = var.bucket_name })
}

# These settings block public policies and ACLs from exposing application data.
resource "aws_s3_bucket_public_access_block" "app" {
  bucket                  = aws_s3_bucket.app.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Bucket ownership controls avoid ACL-based access management for application objects.
resource "aws_s3_bucket_ownership_controls" "app" {
  bucket = aws_s3_bucket.app.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# Default encryption protects objects at rest without requiring application changes.
resource "aws_s3_bucket_server_side_encryption_configuration" "app" {
  bucket = aws_s3_bucket.app.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# The inline policy gives only the backend task role the object actions it needs in this bucket.
resource "aws_iam_role_policy" "backend_bucket_access" {
  name = "${var.environment}-app-bucket-access"
  role = var.backend_task_role_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ListApplicationBucket"
        Effect = "Allow"
        Action = ["s3:ListBucket"]
        Resource = [
          aws_s3_bucket.app.arn
        ]
      },
      {
        Sid    = "ReadWriteApplicationObjects"
        Effect = "Allow"
        Action = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
        Resource = [
          "${aws_s3_bucket.app.arn}/*"
        ]
      }
    ]
  })
}
