output "s3_bucket_name" {
  description = "Terraform state bucket name"
  value       = module.s3_backend.bucket_name
}

output "s3_bucket_url" {
  description = "Terraform state bucket URL"
  value       = module.s3_backend.bucket_url
}

output "dynamodb_table_name" {
  description = "Terraform state locking table"
  value       = module.s3_backend.dynamodb_table_name
}

output "vpc_id" {
  description = "VPC identifier"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "VPC network CIDR"
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet identifiers"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet identifiers"
  value       = module.vpc.private_subnet_ids
}

output "internet_gateway_id" {
  description = "Internet Gateway identifier"
  value       = module.vpc.internet_gateway_id
}

output "nat_gateway_id" {
  description = "NAT Gateway identifier"
  value       = module.vpc.nat_gateway_id
}

output "nat_gateway_public_ip" {
  description = "NAT Gateway public IP address"
  value       = module.vpc.nat_gateway_public_ip
}

output "public_route_table_id" {
  description = "Public route table identifier"
  value       = module.vpc.public_route_table_id
}

output "private_route_table_id" {
  description = "Private route table identifier"
  value       = module.vpc.private_route_table_id
}

output "ecr_repository_url" {
  description = "ECR repository URL for Docker image operations"
  value       = module.ecr.repository_url
}

output "ecr_repository_arn" {
  description = "ARN of the ECR repository"
  value       = module.ecr.repository_arn
}

output "ecr_repository_name" {
  description = "Name of the ECR repository"
  value       = module.ecr.repository_name
}

output "ecr_registry_id" {
  description = "AWS ECR registry identifier"
  value       = module.ecr.registry_id
}
