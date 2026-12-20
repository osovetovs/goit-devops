output "bucket_name" {
  description = "Name of the Terraform state bucket"
  value       = aws_s3_bucket.terraform_state.id
}

output "bucket_url" {
  description = "Regional URL of the Terraform state bucket"
  value       = "https://${aws_s3_bucket.terraform_state.bucket_regional_domain_name}"
}

output "bucket_arn" {
  description = "ARN of the Terraform state bucket"
  value       = aws_s3_bucket.terraform_state.arn
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB locking table"
  value       = aws_dynamodb_table.terraform_locks.name
}

output "dynamodb_table_arn" {
  description = "ARN of the DynamoDB locking table"
  value       = aws_dynamodb_table.terraform_locks.arn
}
