output "endpoint" {
  description = "Database writer hostname"
  value       = var.use_aurora ? aws_rds_cluster.main[0].endpoint : aws_db_instance.main[0].address
}

output "reader_endpoint" {
  description = "Aurora reader endpoint"
  value       = var.use_aurora ? aws_rds_cluster.main[0].reader_endpoint : null
}

output "port" {
  description = "Database connection port"
  value       = local.port
}

output "engine" {
  description = "Selected database engine"
  value       = local.engine
}

output "engine_version" {
  description = "Selected engine version"
  value       = data.aws_rds_engine_version.selected.version
}

output "security_group_id" {
  description = "Database security group ID"
  value       = aws_security_group.main.id
}

output "subnet_group_name" {
  description = "Database subnet group"
  value       = aws_db_subnet_group.main.name
}

output "master_secret_arn" {
  description = "AWS Secrets Manager credentials ARN"
  sensitive   = true
  value       = var.use_aurora ? aws_rds_cluster.main[0].master_user_secret[0].secret_arn : aws_db_instance.main[0].master_user_secret[0].secret_arn
}
