output "cluster_name" {
  description = "Name of the ECS cluster."
  type        = string
  value       = aws_ecs_cluster.this.name
}

output "frontend_service_name" {
  description = "Name of the frontend ECS service."
  type        = string
  value       = aws_ecs_service.frontend.name
}

output "backend_service_name" {
  description = "Name of the backend ECS service."
  type        = string
  value       = aws_ecs_service.backend.name
}

output "log_group_names" {
  description = "Names of the frontend and backend CloudWatch log groups."
  type        = map(string)
  value = {
    frontend = aws_cloudwatch_log_group.frontend.name
    backend  = aws_cloudwatch_log_group.backend.name
  }
}

output "backend_task_role_arn" {
  description = "ARN of the backend ECS task role for application permissions."
  type        = string
  value       = aws_iam_role.task.arn
}

output "frontend_repository_url" {
  description = "URL of the frontend ECR repository."
  type        = string
  value       = aws_ecr_repository.frontend.repository_url
}

output "backend_repository_url" {
  description = "URL of the backend ECR repository."
  type        = string
  value       = aws_ecr_repository.backend.repository_url
}
