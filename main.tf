terraform {
  required_version = ">= 1.10.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-2"

  default_tags {
    tags = {
      Project     = "GoIT-DevOps"
      Environment = "Development"
      ManagedBy   = "Terraform"
      Lesson      = "5"
    }
  }
}

data "aws_caller_identity" "current" {}

module "s3_backend" {
  source = "./modules/s3-backend"

  bucket_name = "goit-devops-tfstate-${data.aws_caller_identity.current.account_id}-us-east-2"
  table_name  = "terraform-locks"
}

module "vpc" {
  source = "./modules/vpc"

  vpc_name       = "lesson-5-vpc"
  vpc_cidr_block = "10.0.0.0/16"

  public_subnets = [
    "10.0.1.0/24",
    "10.0.2.0/24",
    "10.0.3.0/24"
  ]

  private_subnets = [
    "10.0.4.0/24",
    "10.0.5.0/24",
    "10.0.6.0/24"
  ]

  availability_zones = [
    "us-east-2a",
    "us-east-2b",
    "us-east-2c"
  ]
}

module "ecr" {
  source = "./modules/ecr"

  ecr_name     = "lesson-5-ecr"
  scan_on_push = true
}

variable "admin_cidr" {
  description = "Administrator public IPv4 address in CIDR format"
  type        = string
}

module "eks" {
  source = "./modules/eks"

  cluster_name       = "goit-devops-eks"
  cluster_version    = "1.37"
  private_subnet_ids = module.vpc.private_subnet_ids
  allowed_cidr       = var.admin_cidr

  instance_types = ["t3.small"]

  desired_size = 2
  min_size     = 2
  max_size     = 3

  depends_on = [
    module.vpc
  ]
}
