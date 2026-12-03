variable "name" {
  description = "Short name used to identify database resources."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource tags and identifiers."
  type        = string
}

variable "subnet_ids" {
  description = "IDs of private subnets used by the database subnet group."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "Provide at least two private subnet IDs for the database subnet group."
  }
}

variable "security_group_ids" {
  description = "Security group IDs attached to the database instance."
  type        = list(string)
}

variable "instance_class" {
  description = "RDS instance class for the PostgreSQL database."
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "Initial database storage size in GiB."
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Maximum storage size in GiB for RDS storage autoscaling."
  type        = number
  default     = 100
}

variable "database_name" {
  description = "Name of the initial PostgreSQL database."
  type        = string
  default     = "app"
}

variable "master_username" {
  description = "Master database username; the password is managed by RDS in Secrets Manager."
  type        = string
  default     = "appadmin"
}

variable "backup_retention_period" {
  description = "Number of days to retain automated backups."
  type        = number
  default     = 7
}

variable "multi_az" {
  description = "Whether to deploy a standby database in another availability zone."
  type        = bool
  default     = false
}

variable "performance_insights_enabled" {
  description = "Whether to enable Performance Insights for the database."
  type        = bool
  default     = false
}

variable "enable_postgresql_logs" {
  description = "Whether to export PostgreSQL engine logs to CloudWatch Logs."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags applied to database resources."
  type        = map(string)
  default     = {}
}
