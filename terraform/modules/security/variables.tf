variable "name" {
  description = "Short name used to identify the security groups."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource tags."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC where the security groups will be created."
  type        = string
}

variable "frontend_port" {
  description = "Port on which the frontend tasks receive traffic from the ALB."
  type        = number
  default     = 80
}

variable "backend_port" {
  description = "Port on which the backend tasks receive traffic from the ALB."
  type        = number
  default     = 8080
}

variable "rds_port" {
  description = "Port on which PostgreSQL accepts connections from backend tasks."
  type        = number
  default     = 5432
}

variable "tags" {
  description = "Additional tags applied to security groups in this module."
  type        = map(string)
  default     = {}
}
