variable "name" {
  description = "Short name used to identify load balancer resources."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource tags."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC that contains the load balancer and target groups."
  type        = string
}

variable "public_subnet_ids" {
  description = "IDs of public subnets where the internet-facing ALB is placed."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "Provide at least two public subnet IDs for the ALB."
  }
}

variable "alb_security_group_id" {
  description = "Security group ID attached to the ALB."
  type        = string
}

variable "frontend_port" {
  description = "Port used by frontend targets."
  type        = number
  default     = 80
}

variable "backend_port" {
  description = "Port used by backend targets."
  type        = number
  default     = 8080
}

variable "frontend_health_check_path" {
  description = "HTTP path used to check frontend target health."
  type        = string
  default     = "/"
}

variable "backend_health_check_path" {
  description = "HTTP path used to check backend target health."
  type        = string
  default     = "/actuator/health"
}

variable "tags" {
  description = "Additional tags applied to load balancer resources."
  type        = map(string)
  default     = {}
}
