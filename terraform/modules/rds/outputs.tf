output "db_endpoint" {
  description = "DNS endpoint and port of the PostgreSQL database."
  type        = string
  value       = aws_db_instance.this.endpoint
}

output "db_secret_arn" {
  description = "ARN of the Secrets Manager secret containing the database master credentials."
  type        = string
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}

output "db_instance_identifier" {
  description = "Identifier of the RDS PostgreSQL instance."
  type        = string
  value       = aws_db_instance.this.identifier
}
