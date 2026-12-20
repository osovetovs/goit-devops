resource "aws_db_parameter_group" "main" {
  count       = var.use_aurora ? 0 : 1
  name_prefix = "${var.name}-params-"
  family      = data.aws_rds_engine_version.selected.parameter_group_family
  description = "Custom RDS database parameters"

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

resource "aws_db_instance" "main" {
  count = var.use_aurora ? 0 : 1

  identifier     = var.name
  engine         = local.engine
  engine_version = data.aws_rds_engine_version.selected.version
  instance_class = local.instance_class

  db_name                     = var.db_name
  username                    = var.username
  manage_master_user_password = true

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  port                   = local.port
  multi_az               = var.multi_az
  publicly_accessible    = false
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.main.id]
  parameter_group_name   = aws_db_parameter_group.main[0].name

  backup_retention_period    = var.backup_retention_period
  deletion_protection        = var.deletion_protection
  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.name}-final-${formatdate("YYYYMMDDhhmmss", timestamp())}"

  tags = local.tags

  lifecycle {
    ignore_changes = [final_snapshot_identifier]
  }
}
