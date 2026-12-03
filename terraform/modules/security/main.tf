locals {
  common_tags = merge(var.tags, {
    Name        = var.name
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

# The ALB security group accepts web requests from clients on HTTP and HTTPS.
resource "aws_security_group" "alb" {
  name        = "${var.name}-alb"
  description = "Allows public HTTP and HTTPS access to the application load balancer."
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTP from internet clients"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from internet clients"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow the ALB to reach its targets and required services."
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, { Name = "${var.name}-alb" })
}

# The frontend security group limits frontend task ingress to the ALB.
resource "aws_security_group" "frontend" {
  name        = "${var.name}-frontend"
  description = "Allows frontend task traffic only from the application load balancer."
  vpc_id      = var.vpc_id

  ingress {
    description     = "Frontend requests from the ALB"
    from_port       = var.frontend_port
    to_port         = var.frontend_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "Allow outbound connections needed by frontend tasks."
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, { Name = "${var.name}-frontend" })
}

# The backend security group limits API ingress to requests sent through the ALB.
resource "aws_security_group" "backend" {
  name        = "${var.name}-backend"
  description = "Allows backend task traffic only from the application load balancer."
  vpc_id      = var.vpc_id

  ingress {
    description     = "API requests from the ALB"
    from_port       = var.backend_port
    to_port         = var.backend_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "Allow outbound connections needed by backend tasks."
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, { Name = "${var.name}-backend" })
}

# The database security group permits PostgreSQL access only from backend tasks.
resource "aws_security_group" "rds" {
  name        = "${var.name}-rds"
  description = "Allows PostgreSQL connections only from backend tasks."
  vpc_id      = var.vpc_id

  ingress {
    description     = "PostgreSQL connections from backend tasks"
    from_port       = var.rds_port
    to_port         = var.rds_port
    protocol        = "tcp"
    security_groups = [aws_security_group.backend.id]
  }

  egress {
    description = "Allow database responses and required outbound connections."
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(local.common_tags, { Name = "${var.name}-rds" })
}
