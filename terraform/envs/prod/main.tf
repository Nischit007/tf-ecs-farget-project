data "aws_caller_identity" "current" {}

locals {
  common_tags = merge(var.tags, {
    Project     = "himali-tech"
    Environment = "prod"
    ManagedBy   = "Terraform"
    Account     = data.aws_caller_identity.current.account_id
  })
}

module "vpc" {
  source               = "../../modules/vpc"
  name                 = var.name
  environment          = "prod"
  region               = var.region
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  nat_gateway_count    = var.nat_gateway_count
  tags                 = local.common_tags
}

module "security" {
  source      = "../../modules/security"
  name        = var.name
  environment = "prod"
  vpc_id      = module.vpc.vpc_id
  tags        = local.common_tags
}

module "rds" {
  source                       = "../../modules/rds"
  name                         = var.name
  environment                  = "prod"
  subnet_ids                   = values(module.vpc.private_subnet_ids)
  security_group_ids           = [module.security.rds_sg_id]
  instance_class               = var.instance_class
  backup_retention_period      = var.backup_retention_period
  multi_az                     = var.rds_multi_az
  performance_insights_enabled = false
  enable_postgresql_logs       = var.enable_postgresql_logs
  tags                         = local.common_tags
}

module "s3" {
  source                 = "../../modules/s3"
  bucket_name            = "${var.name}-app-${data.aws_caller_identity.current.account_id}"
  environment            = "prod"
  backend_task_role_name = "${var.name}-ecs-task"
  tags                   = local.common_tags
}

module "alb" {
  source                = "../../modules/alb"
  name                  = var.name
  environment           = "prod"
  vpc_id                = module.vpc.vpc_id
  public_subnet_ids     = values(module.vpc.public_subnet_ids)
  alb_security_group_id = module.security.alb_sg_id
  tags                  = local.common_tags
}

module "ecs" {
  source                     = "../../modules/ecs"
  name                       = var.name
  environment                = "prod"
  region                     = var.region
  private_subnet_ids         = values(module.vpc.private_subnet_ids)
  frontend_security_group_id = module.security.frontend_sg_id
  backend_security_group_id  = module.security.backend_sg_id
  frontend_target_group_arn  = module.alb.frontend_tg_arn
  backend_target_group_arn   = module.alb.backend_tg_arn
  frontend_image_uri         = var.frontend_image_uri
  backend_image_uri          = var.backend_image_uri
  log_retention_in_days      = var.log_retention_in_days
  db_endpoint                = module.rds.db_endpoint
  db_secret_arn              = module.rds.db_secret_arn
  tags                       = local.common_tags
}

module "monitoring" {
  source                                 = "../../modules/monitoring"
  name                                   = var.name
  environment                            = "prod"
  alarm_email                            = var.alarm_email
  alb_arn_suffix                         = module.alb.alb_arn_suffix
  frontend_target_group_arn_suffix       = module.alb.frontend_tg_arn_suffix
  backend_target_group_arn_suffix        = module.alb.backend_tg_arn_suffix
  ecs_cluster_name                       = module.ecs.cluster_name
  frontend_service_name                  = module.ecs.frontend_service_name
  backend_service_name                   = module.ecs.backend_service_name
  backend_log_group_name                 = module.ecs.log_group_names.backend
  db_instance_identifier                 = module.rds.db_instance_identifier
  alb_5xx_threshold                      = var.alb_5xx_threshold
  unhealthy_host_threshold               = var.unhealthy_host_threshold
  ecs_cpu_threshold                      = var.ecs_cpu_threshold
  ecs_memory_threshold                   = var.ecs_memory_threshold
  rds_cpu_threshold                      = var.rds_cpu_threshold
  rds_free_storage_threshold_bytes       = var.rds_free_storage_threshold_bytes
  max_database_connections               = var.max_database_connections
  database_connections_threshold_percent = var.database_connections_threshold_percent
  backend_error_threshold                = var.backend_error_threshold
  tags                                   = local.common_tags
}
