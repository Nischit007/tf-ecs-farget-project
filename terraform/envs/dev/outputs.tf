output "alb_dns_name" {
  description = "DNS name for accessing the dev application through the ALB."
  type        = string
  value       = module.alb.alb_dns_name
}

output "vpc_id" {
  description = "ID of the dev VPC."
  type        = string
  value       = module.vpc.vpc_id
}

output "frontend_repository_url" {
  description = "ECR repository URL for frontend container images."
  type        = string
  value       = module.ecs.frontend_repository_url
}

output "backend_repository_url" {
  description = "ECR repository URL for backend container images."
  type        = string
  value       = module.ecs.backend_repository_url
}

output "dashboard_name" {
  description = "Name of the dev CloudWatch dashboard."
  type        = string
  value       = module.monitoring.dashboard_name
}
