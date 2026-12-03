output "alb_sg_id" {
  description = "ID of the ALB security group."
  type        = string
  value       = aws_security_group.alb.id
}

output "frontend_sg_id" {
  description = "ID of the frontend task security group."
  type        = string
  value       = aws_security_group.frontend.id
}

output "backend_sg_id" {
  description = "ID of the backend task security group."
  type        = string
  value       = aws_security_group.backend.id
}

output "rds_sg_id" {
  description = "ID of the RDS security group."
  type        = string
  value       = aws_security_group.rds.id
}
