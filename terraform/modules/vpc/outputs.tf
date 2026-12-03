output "vpc_id" {
  description = "ID of the application VPC."
  type        = string
  value       = aws_vpc.this.id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets, keyed by availability zone."
  type        = map(string)
  value       = { for az, subnet in aws_subnet.public : az => subnet.id }
}

output "private_subnet_ids" {
  description = "IDs of the private subnets, keyed by availability zone."
  type        = map(string)
  value       = { for az, subnet in aws_subnet.private : az => subnet.id }
}
