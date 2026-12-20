variable "bucket_name" {
  description = "Unique S3 bucket name for Terraform state storage"
  type        = string
}

variable "table_name" {
  description = "DynamoDB table name for Terraform state locking"
  type        = string
  default     = "terraform-locks"
}
