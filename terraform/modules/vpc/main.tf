data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_caller_identity" "current" {}

locals {
  common_tags = merge(var.tags, {
    Name        = var.name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Account     = data.aws_caller_identity.current.account_id
  })

  az_count = min(length(data.aws_availability_zones.available.names), length(var.public_subnet_cidrs), length(var.private_subnet_cidrs))
  azs      = slice(data.aws_availability_zones.available.names, 0, local.az_count)

  public_subnets = {
    for index, az in local.azs : az => var.public_subnet_cidrs[index]
  }
  private_subnets = {
    for index, az in local.azs : az => var.private_subnet_cidrs[index]
  }

  nat_azs = {
    for index, az in local.azs : az => index
    if index < min(var.nat_gateway_count, local.az_count)
  }
}

# The VPC provides an isolated network boundary for the application tiers.
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.common_tags, { Name = "${var.name}-vpc" })
}

# Public subnets host internet-facing network components such as the ALB and NAT gateways.
resource "aws_subnet" "public" {
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.this.id
  cidr_block              = each.value
  availability_zone       = each.key
  map_public_ip_on_launch = true

  tags = merge(local.common_tags, { Name = "${var.name}-public-${each.key}" })
}

# Private subnets keep application tasks and databases off direct public addressing.
resource "aws_subnet" "private" {
  for_each = local.private_subnets

  vpc_id            = aws_vpc.this.id
  cidr_block        = each.value
  availability_zone = each.key

  tags = merge(local.common_tags, { Name = "${var.name}-private-${each.key}" })
}

# The internet gateway gives public subnets a route to and from the internet.
resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.common_tags, { Name = "${var.name}-igw" })
}

# Public route tables send internet-bound traffic to the internet gateway.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this.id
  }

  tags = merge(local.common_tags, { Name = "${var.name}-public" })
}

# Each public subnet uses the route table that reaches the internet gateway.
resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# NAT gateways let private workloads make outbound connections without public IPs.
resource "aws_eip" "nat" {
  for_each = local.nat_azs
  domain   = "vpc"

  depends_on = [aws_internet_gateway.this]
  tags       = merge(local.common_tags, { Name = "${var.name}-nat-${each.key}" })
}

# Each configured NAT gateway is placed in its corresponding public subnet.
resource "aws_nat_gateway" "this" {
  for_each = local.nat_azs

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.public[each.key].id

  tags = merge(local.common_tags, { Name = "${var.name}-nat-${each.key}" })
}

# Private route tables use a NAT gateway when one is configured for the VPC.
resource "aws_route_table" "private" {
  for_each = local.private_subnets
  vpc_id   = aws_vpc.this.id

  dynamic "route" {
    for_each = var.nat_gateway_count > 0 && local.az_count > 0 ? [1] : []
    content {
      cidr_block     = "0.0.0.0/0"
      nat_gateway_id = aws_nat_gateway.this[local.azs[index(local.azs, each.key) % length(local.nat_azs)]].id
    }
  }

  tags = merge(local.common_tags, { Name = "${var.name}-private-${each.key}" })
}

# Each private subnet is associated with its own route table for AZ-aware routing.
resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[each.key].id
}

# The gateway endpoint keeps S3 traffic on AWS's private network without NAT charges.
resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.this.id
  service_name      = "com.amazonaws.${var.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [for route_table in aws_route_table.private : route_table.id]

  tags = merge(local.common_tags, { Name = "${var.name}-s3" })
}
