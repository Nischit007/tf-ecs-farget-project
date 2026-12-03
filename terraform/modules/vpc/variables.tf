variable "name" {
  description = "Short name used to identify resources in this VPC."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource tags."
  type        = string
}

variable "region" {
  description = "AWS region where the VPC will be created."
  type        = string
  default     = "ap-south-1"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string
}

variable "public_subnet_cidrs" {
  description = "One public subnet CIDR for each selected availability zone."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) > 0
    error_message = "At least one public subnet CIDR is required."
  }
}

variable "private_subnet_cidrs" {
  description = "One private subnet CIDR for each selected availability zone."
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_cidrs) == length(var.public_subnet_cidrs)
    error_message = "Provide one private subnet CIDR for every public subnet CIDR."
  }
}

variable "nat_gateway_count" {
  description = "Number of NAT gateways; use zero to disable private subnet internet egress."
  type        = number
  default     = 1

  validation {
    condition     = var.nat_gateway_count >= 0 && floor(var.nat_gateway_count) == var.nat_gateway_count
    error_message = "nat_gateway_count must be a non-negative whole number."
  }
}

variable "tags" {
  description = "Additional tags applied to resources in this module."
  type        = map(string)
  default     = {}
}
