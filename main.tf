terraform {
  required_version = ">= 1.10.0, < 2.0.0"

  required_providers {
    helm = {
      source  = "hashicorp/helm"
      version = "~> 3.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.38"
    }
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

module "jenkins" {
  source = "./modules/jenkins"

  namespace     = "jenkins"
  chart_version = "5.15.19"
  storage_class = kubernetes_storage_class_v1.jenkins_gp3.metadata[0].name

  depends_on = [
    module.eks,
    aws_eks_pod_identity_association.jenkins_agent
  ]
}

module "argo_cd" {
  source = "./modules/argo_cd"

  namespace       = "argocd"
  chart_version   = "10.20.12"
  repo_url        = "https://github.com/osovetovs/goit-devops-gitops.git"
  target_revision = "final-project"

  depends_on = [module.eks]
}

variable "use_aurora" {
  description = "Enable Aurora instead of standard RDS"
  type        = bool
  default     = false
}

variable "db_engine" {
  description = "Database engine"
  type        = string
  default     = "postgres"
}

module "rds" {
  source = "./modules/rds"

  name       = "goit-db"
  use_aurora = var.use_aurora
  engine     = var.db_engine
  multi_az   = false

  vpc_id                    = module.vpc.vpc_id
  subnet_ids                = module.vpc.private_subnet_ids
  allowed_security_group_id = module.eks.cluster_security_group_id

  backup_retention_period = 1
  deletion_protection     = false

  tags = {
    Project = "GoIT-DevOps"
    Lesson  = "DB-Module"
  }
}

module "monitoring" {
  source = "./modules/monitoring"

  namespace     = "monitoring"
  chart_version = trimspace(file("${path.module}/modules/monitoring/version.txt"))

  depends_on = [module.eks]
}
