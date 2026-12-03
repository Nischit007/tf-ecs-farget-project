variable "name" {
  description = "Short name used to identify ECS resources."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource names and tags."
  type        = string
}

variable "region" {
  description = "AWS region used by the ECS awslogs driver."
  type        = string
  default     = "ap-south-1"
}

variable "private_subnet_ids" {
  description = "Private subnet IDs where Fargate tasks run."
  type        = list(string)
}

variable "frontend_security_group_id" {
  description = "Security group ID attached to the frontend service."
  type        = string
}

variable "backend_security_group_id" {
  description = "Security group ID attached to the backend service."
  type        = string
}

variable "frontend_target_group_arn" {
  description = "ALB target group ARN for frontend tasks."
  type        = string
}

variable "backend_target_group_arn" {
  description = "ALB target group ARN for backend tasks."
  type        = string
}

variable "frontend_image_uri" {
  description = "Container image URI to run for the frontend service."
  type        = string
  default     = "public.ecr.aws/docker/library/nginx:stable"
}

variable "backend_image_uri" {
  description = "Container image URI to run for the backend service."
  type        = string
  default     = "public.ecr.aws/docker/library/amazoncorretto:17-alpine"
}

variable "frontend_container_port" {
  description = "Port exposed by the frontend container and target group."
  type        = number
  default     = 80
}

variable "backend_container_port" {
  description = "Port exposed by the backend container and target group."
  type        = number
  default     = 8080
}

variable "frontend_cpu" {
  description = "CPU units assigned to the frontend Fargate task."
  type        = number
  default     = 256
}

variable "frontend_memory" {
  description = "Memory in MiB assigned to the frontend Fargate task."
  type        = number
  default     = 512
}

variable "backend_cpu" {
  description = "CPU units assigned to the backend Fargate task."
  type        = number
  default     = 512
}

variable "backend_memory" {
  description = "Memory in MiB assigned to the backend Fargate task."
  type        = number
  default     = 1024
}

variable "frontend_desired_count" {
  description = "Desired number of frontend Fargate tasks."
  type        = number
  default     = 1
}

variable "backend_desired_count" {
  description = "Desired number of backend Fargate tasks."
  type        = number
  default     = 1
}

variable "log_retention_in_days" {
  description = "Number of days to retain frontend and backend container logs."
  type        = number
  default     = 7
}

variable "db_endpoint" {
  description = "RDS endpoint hostname and port supplied to the backend container."
  type        = string
}

variable "db_secret_arn" {
  description = "Secrets Manager ARN containing the RDS master username and password."
  type        = string
}

variable "tags" {
  description = "Additional tags applied to ECS resources."
  type        = map(string)
  default     = {}
}
