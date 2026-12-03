locals {
  common_tags = merge(var.tags, {
    Name        = var.name
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

# The subnet group places the database network interfaces only in private subnets.
resource "aws_db_subnet_group" "this" {
  name        = "${var.name}-db-subnets"
  description = "Private subnets for the ${var.name} PostgreSQL database."
  subnet_ids  = var.subnet_ids

  tags = merge(local.common_tags, { Name = "${var.name}-db-subnets" })
}

# The database provides private PostgreSQL storage and keeps its master password in Secrets Manager.
# No prevent_destroy lifecycle is set because lifecycle values cannot vary by environment; this keeps intentional dev teardown possible.
resource "aws_db_instance" "this" {
  identifier                      = "${var.name}-postgres"
  engine                          = "postgres"
  engine_version                  = "16"
  instance_class                  = var.instance_class
  allocated_storage               = var.allocated_storage
  max_allocated_storage           = var.max_allocated_storage
  storage_type                    = "gp3"
  storage_encrypted               = true
  db_name                         = var.database_name
  username                        = var.master_username
  manage_master_user_password     = true
  db_subnet_group_name            = aws_db_subnet_group.this.name
  vpc_security_group_ids          = var.security_group_ids
  publicly_accessible             = false
  backup_retention_period         = var.backup_retention_period
  multi_az                        = var.multi_az
  performance_insights_enabled    = var.performance_insights_enabled
  enabled_cloudwatch_logs_exports = var.enable_postgresql_logs ? ["postgresql"] : []
  auto_minor_version_upgrade      = true
  apply_immediately               = false
  deletion_protection             = false
  skip_final_snapshot             = true

  tags = local.common_tags
}
