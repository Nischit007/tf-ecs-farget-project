variable "name" {
  description = "Short name used to identify monitoring resources."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names and tags."
  type        = string
}

variable "alarm_email" {
  description = "Email address that receives alarm notifications after confirming the SNS subscription."
  type        = string
}

variable "alb_arn_suffix" {
  description = "ARN suffix of the ALB for CloudWatch metric dimensions."
  type        = string
}

variable "frontend_target_group_arn_suffix" {
  description = "ARN suffix of the frontend target group for CloudWatch metric dimensions."
  type        = string
}

variable "backend_target_group_arn_suffix" {
  description = "ARN suffix of the backend target group for CloudWatch metric dimensions."
  type        = string
}

variable "ecs_cluster_name" {
  description = "ECS cluster name used in service metric dimensions."
  type        = string
}

variable "frontend_service_name" {
  description = "Frontend ECS service name used in metric dimensions and the dashboard."
  type        = string
}

variable "backend_service_name" {
  description = "Backend ECS service name used in metric dimensions and the dashboard."
  type        = string
}

variable "backend_log_group_name" {
  description = "Backend CloudWatch log group searched for ERROR lines."
  type        = string
}

variable "db_instance_identifier" {
  description = "RDS DB instance identifier used in metric dimensions."
  type        = string
}

variable "alb_5xx_threshold" {
  description = "ALB target 5XX response count that triggers an alarm over five minutes."
  type        = number
  default     = 5
}

variable "unhealthy_host_threshold" {
  description = "Unhealthy target count that triggers an alarm."
  type        = number
  default     = 1
}

variable "ecs_cpu_threshold" {
  description = "ECS CPU utilization percentage that triggers service alarms."
  type        = number
  default     = 80
}

variable "ecs_memory_threshold" {
  description = "ECS memory utilization percentage that triggers service alarms."
  type        = number
  default     = 80
}

variable "rds_cpu_threshold" {
  description = "RDS CPU utilization percentage that triggers an alarm."
  type        = number
  default     = 80
}

variable "rds_free_storage_threshold_bytes" {
  description = "Minimum free RDS storage in bytes before an alarm triggers."
  type        = number
  default     = 2147483648
}

variable "max_database_connections" {
  description = "Configured maximum database connections used to calculate the alarm threshold."
  type        = number
  default     = 100
}

variable "database_connections_threshold_percent" {
  description = "Percent of max_database_connections that triggers the connection alarm."
  type        = number
  default     = 80
}

variable "backend_error_threshold" {
  description = "Number of matching backend ERROR log events in five minutes that triggers an alarm."
  type        = number
  default     = 5
}

variable "tags" {
  description = "Additional tags applied to monitoring resources."
  type        = map(string)
  default     = {}
}
