variable "name" {
  description = "Database resource name"
  type        = string
  default     = "goit-db"
}

variable "use_aurora" {
  description = "Use Aurora instead of standard RDS"
  type        = bool
  default     = false
}

variable "engine" {
  description = "Database engine"
  type        = string
  default     = "postgres"

  validation {
    condition     = contains(["postgres", "mysql"], var.engine)
    error_message = "Choose postgres or mysql."
  }
}

variable "engine_version" {
  description = "Engine version or null for automatic selection"
  type        = string
  default     = null
}

variable "instance_class" {
  description = "Database instance class or automatic selection"
  type        = string
  default     = null
}

variable "multi_az" {
  description = "Enable Multi-AZ deployment"
  type        = bool
  default     = false
}

variable "allocated_storage" {
  description = "RDS storage in GiB"
  type        = number
  default     = 20
}

variable "db_name" {
  description = "Initial database name"
  type        = string
  default     = "goitdb"
}

variable "username" {
  description = "Master database username"
  type        = string
  default     = "goitadmin"
}

variable "vpc_id" {
  description = "VPC identifier"
  type        = string
}

variable "subnet_ids" {
  description = "Private database subnets"
  type        = list(string)
}

variable "allowed_security_group_id" {
  description = "Security group permitted to access the database"
  type        = string
}

variable "backup_retention_period" {
  description = "Backup retention in days"
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Protect database against deletion"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional resource tags"
  type        = map(string)
  default     = {}
}
