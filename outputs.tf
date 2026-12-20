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

output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "Kubernetes API endpoint"
  value       = module.eks.cluster_endpoint
}

output "eks_cluster_version" {
  description = "Kubernetes version"
  value       = module.eks.cluster_version
}

output "eks_node_group_name" {
  description = "Managed worker node group"
  value       = module.eks.node_group_name
}

output "eks_node_group_status" {
  description = "Worker node group status"
  value       = module.eks.node_group_status
}

output "eks_security_group_id" {
  description = "EKS cluster security group"
  value       = module.eks.cluster_security_group_id
}

output "configure_kubectl" {
  description = "Command to configure kubectl access"
  value       = "aws eks update-kubeconfig --region us-east-2 --name ${module.eks.cluster_name}"
}

output "jenkins_agent_role_arn" {
  description = "IAM role used by Jenkins Kubernetes agents"
  value       = aws_iam_role.jenkins_agent.arn
}

output "cicd_node_group_name" {
  description = "CI/CD worker node group"
  value       = module.eks.cicd_node_group_name
}

output "ebs_csi_driver_version" {
  description = "Installed EBS CSI driver version"
  value       = module.eks.ebs_csi_version
}

output "jenkins_url" {
  value = module.jenkins.url
}

output "jenkins_status" {
  value = module.jenkins.status
}

output "argocd_url" {
  value = module.argo_cd.url
}

output "argocd_status" {
  value = module.argo_cd.status
}

output "database_endpoint" {
  value = module.rds.endpoint
}

output "database_engine" {
  value = module.rds.engine
}

output "database_port" {
  value = module.rds.port
}

output "database_reader_endpoint" {
  value = module.rds.reader_endpoint
}

output "database_secret_arn" {
  value     = module.rds.master_secret_arn
  sensitive = true
}

output "grafana_url" {
  description = "Grafana local URL"
  value       = module.monitoring.grafana_url
}

output "monitoring_status" {
  description = "Monitoring Helm release status"
  value       = module.monitoring.status
}
