output "sns_topic_arn" {
  description = "ARN of the SNS topic used for alarm notifications."
  type        = string
  value       = aws_sns_topic.alarms.arn
}

output "dashboard_name" {
  description = "Name of the CloudWatch dashboard."
  type        = string
  value       = aws_cloudwatch_dashboard.this.dashboard_name
}
