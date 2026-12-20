locals {
  engine = var.use_aurora ? (
    var.engine == "postgres" ? "aurora-postgresql" : "aurora-mysql"
  ) : var.engine

  port = var.engine == "postgres" ? 5432 : 3306

  instance_class = coalesce(
    var.instance_class,
    var.use_aurora ? "db.r6g.large" : "db.t3.micro"
  )

  tags = merge(var.tags, {
    Name      = var.name
    ManagedBy = "Terraform"
  })
}

data "aws_rds_engine_version" "selected" {
  engine       = local.engine
  version      = var.engine_version
  default_only = var.engine_version == null
}

resource "aws_db_subnet_group" "main" {
  name       = "${var.name}-subnets"
  subnet_ids = var.subnet_ids
  tags       = local.tags

  lifecycle {
    precondition {
      condition     = length(distinct(var.subnet_ids)) >= 2
      error_message = "At least two distinct subnets are required."
    }
  }
}

resource "aws_security_group" "main" {
  name_prefix = "${var.name}-sg-"
  description = "Database access from authorized workloads"
  vpc_id      = var.vpc_id
  tags        = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "database" {
  security_group_id            = aws_security_group.main.id
  referenced_security_group_id = var.allowed_security_group_id
  ip_protocol                  = "tcp"
  from_port                    = local.port
  to_port                      = local.port
  description                  = "Allow database connections from EKS"
  tags                         = local.tags
}
