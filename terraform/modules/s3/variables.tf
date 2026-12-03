variable "bucket_name" {
  description = "Globally unique name for the application S3 bucket."
  type        = string
}

variable "environment" {
  description = "Environment name used in resource tags."
  type        = string
}

variable "backend_task_role_name" {
  description = "Name of the backend ECS task role that receives access to the bucket."
  type        = string
}

variable "tags" {
  description = "Additional tags applied to the bucket."
  type        = map(string)
  default     = {}
}
