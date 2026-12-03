output "alb_dns_name" {
  description = "DNS name clients use to reach the application load balancer."
  type        = string
  value       = aws_lb.this.dns_name
}

output "alb_arn_suffix" {
  description = "ARN suffix of the application load balancer for CloudWatch metrics."
  type        = string
  value       = aws_lb.this.arn_suffix
}

output "frontend_tg_arn" {
  description = "ARN of the frontend target group."
  type        = string
  value       = aws_lb_target_group.frontend.arn
}

output "backend_tg_arn" {
  description = "ARN of the backend target group."
  type        = string
  value       = aws_lb_target_group.backend.arn
}

output "backend_tg_arn_suffix" {
  description = "ARN suffix of the backend target group for CloudWatch metrics."
  type        = string
  value       = aws_lb_target_group.backend.arn_suffix
}
