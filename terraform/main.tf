provider "aws" {
  region = var.aws_region
}

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs         = slice(data.aws_availability_zones.available.names, 0, 2)
  name_prefix = "portfolio-web-${var.environment}"
  public_subnet_cidrs = [
    for idx in range(length(local.azs)) : cidrsubnet(var.vpc_cidr, 4, idx)
  ]
  private_subnet_cidrs = [
    for idx in range(length(local.azs)) : cidrsubnet(var.vpc_cidr, 4, idx + 8)
  ]
  tags = {
    Application = "portfolio-web"
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}
