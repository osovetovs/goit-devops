resource "aws_rds_cluster_parameter_group" "main" {
  count       = var.use_aurora ? 1 : 0
  name_prefix = "${var.name}-cluster-params-"
  family      = data.aws_rds_engine_version.selected.parameter_group_family
  description = "Aurora cluster parameter group"

  tags = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_db_parameter_group" "aurora" {
  count       = var.use_aurora ? 1 : 0
  name_prefix = "${var.name}-aurora-params-"
  family      = data.aws_rds_engine_version.selected.parameter_group_family

  dynamic "parameter" {
    for_each = var.engine == "postgres" ? tomap({
      max_connections = "100"
      log_statement   = "ddl"
      work_mem        = "4096"
      }) : tomap({
      max_connections = "100"
      slow_query_log  = "1"
      long_query_time = "2"
    })

    content {
      name         = parameter.key
      value        = parameter.value
      apply_method = "pending-reboot"
    }
  }

  tags = local.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_rds_cluster" "main" {
  count = var.use_aurora ? 1 : 0

  cluster_identifier = var.name
  engine             = local.engine
  engine_version     = data.aws_rds_engine_version.selected.version
  database_name      = var.db_name
  master_username    = var.username

  manage_master_user_password = true
  storage_encrypted           = true
  port                        = local.port

  db_subnet_group_name            = aws_db_subnet_group.main.name
  vpc_security_group_ids          = [aws_security_group.main.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.main[0].name

  backup_retention_period = var.backup_retention_period
  deletion_protection     = var.deletion_protection
  copy_tags_to_snapshot   = true

  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.name}-aurora-final-${formatdate("YYYYMMDDhhmmss", timestamp())}"

  tags = local.tags

  lifecycle {
    ignore_changes = [final_snapshot_identifier]
  }
}

resource "aws_rds_cluster_instance" "main" {
  count = var.use_aurora ? (var.multi_az ? 2 : 1) : 0

  identifier         = "${var.name}-${count.index + 1}"
  cluster_identifier = aws_rds_cluster.main[0].id
  instance_class     = local.instance_class
  engine             = local.engine
  engine_version     = aws_rds_cluster.main[0].engine_version

  db_subnet_group_name       = aws_db_subnet_group.main.name
  db_parameter_group_name    = aws_db_parameter_group.aurora[0].name
  publicly_accessible        = false
  auto_minor_version_upgrade = true
  promotion_tier             = count.index

  tags = local.tags
}
