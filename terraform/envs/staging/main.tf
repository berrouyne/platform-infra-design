############################################
# Staging environment entry point
# This file wires together all infrastructure
# modules for the staging environment.
############################################

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

############################################
# Network boundary
############################################

module "network" {
  source = "../../modules/network"

  env        = var.env
  vpc_cidr  = var.vpc_cidr
  az_count  = var.az_count
}

############################################
# IAM roles
############################################

module "iam" {
  source = "../../modules/iam"

  env = var.env
}

############################################
# Database (PostgreSQL)
############################################

module "database" {
  source = "../../modules/database"

  env            = var.env
  vpc_id         = module.network.vpc_id
  private_subnets = module.network.private_subnet_ids
}

############################################
# Cache (Redis)
############################################

module "cache" {
  source = "../../modules/cache"

  env            = var.env
  vpc_id         = module.network.vpc_id
  private_subnets = module.network.private_subnet_ids
}

############################################
# Compute (API + Worker)
############################################

module "compute" {
  source = "../../modules/compute"

  env              = var.env
  vpc_id           = module.network.vpc_id
  private_subnets  = module.network.private_subnet_ids

  app_runtime_role_arn = module.iam.app_runtime_role_arn
  cicd_role_arn        = module.iam.cicd_role_arn
}
