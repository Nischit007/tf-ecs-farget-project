variable "region" {
  description = "AWS region where the prod environment is deployed."
  type        = string
  default     = "ap-south-1"
}

variable "name" {
  description = "Short unique prefix used to name prod environment resources."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the prod VPC."
  type        = string
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDR blocks, one for each selected availability zone."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDR blocks, one for each selected availability zone."
  type        = list(string)
}

variable "nat_gateway_count" {
  description = "Number of NAT gateways used for private subnet outbound access."
  type        = number
  default     = 1
}

variable "frontend_image_uri" {
  description = "Frontend container image URI; replace the placeholder with an ECR image URI when ready."
  type        = string
  default     = "public.ecr.aws/docker/library/nginx:stable"
}

variable "backend_image_uri" {
  description = "Backend container image URI; replace the placeholder with an ECR image URI when ready."
  type        = string
  default     = "public.ecr.aws/docker/library/amazoncorretto:17-alpine"
}

variable "instance_class" {
  description = "RDS instance class for the PostgreSQL database."
  type        = string
  default     = "db.t4g.micro"
}

variable "backup_retention_period" {
  description = "Number of days to retain automated RDS backups."
  type        = number
  default     = 7
}

variable "rds_multi_az" {
  description = "Whether to deploy RDS with a standby in another availability zone."
  type        = bool
  default     = false
}

variable "enable_postgresql_logs" {
  description = "Whether to export PostgreSQL engine logs to CloudWatch Logs."
  type        = bool
  default     = true
}

variable "alarm_email" {
  description = "Email address for CloudWatch alarm notifications."
  type        = string
}

variable "log_retention_in_days" {
  description = "Number of days to retain ECS container logs."
  type        = number
  default     = 7
}

variable "alb_5xx_threshold" {
  description = "ALB target 5XX response count that triggers the five-minute alarm."
  type        = number
  default     = 5
}

variable "unhealthy_host_threshold" {
  description = "Unhealthy target count that triggers the ALB target alarm."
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
  description = "RDS CPU utilization percentage that triggers its alarm."
  type        = number
  default     = 80
}

variable "rds_free_storage_threshold_bytes" {
  description = "Minimum free RDS storage in bytes before an alarm triggers."
  type        = number
  default     = 2147483648
}

variable "max_database_connections" {
  description = "Maximum database connection count used to calculate its alarm threshold."
  type        = number
  default     = 100
}

variable "database_connections_threshold_percent" {
  description = "Percent of the connection maximum that triggers the RDS alarm."
  type        = number
  default     = 80
}

variable "backend_error_threshold" {
  description = "Backend ERROR events in five minutes that trigger the log alarm."
  type        = number
  default     = 5
}

variable "tags" {
  description = "Additional tags applied across the prod environment."
  type        = map(string)
  default     = {}
}
