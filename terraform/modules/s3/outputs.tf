output "bucket_arn" {
  description = "ARN of the application S3 bucket."
  type        = string
  value       = aws_s3_bucket.app.arn
}

output "bucket_name" {
  description = "Name of the application S3 bucket."
  type        = string
  value       = aws_s3_bucket.app.bucket
}
