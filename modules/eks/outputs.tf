output "cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint"
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_version" {
  description = "Kubernetes cluster version"
  value       = aws_eks_cluster.main.version
}

output "cluster_arn" {
  description = "EKS cluster ARN"
  value       = aws_eks_cluster.main.arn
}

output "cluster_security_group_id" {
  description = "EKS cluster security group ID"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "cluster_certificate_authority" {
  description = "Cluster certificate authority data"
  value       = aws_eks_cluster.main.certificate_authority[0].data
  sensitive   = true
}

output "node_group_name" {
  description = "Managed node group name"
  value       = aws_eks_node_group.main.node_group_name
}

output "node_group_status" {
  description = "Managed node group status"
  value       = aws_eks_node_group.main.status
}

output "node_role_arn" {
  description = "Worker node IAM role ARN"
  value       = aws_iam_role.nodes.arn
}

output "cicd_node_group_name" {
  description = "CI/CD worker node group"
  value       = aws_eks_node_group.cicd.node_group_name
}

output "ebs_csi_role_arn" {
  description = "IAM role for the EBS CSI controller"
  value       = aws_iam_role.ebs_csi.arn
}

output "ebs_csi_version" {
  description = "Installed EBS CSI driver version"
  value       = aws_eks_addon.ebs_csi.addon_version
}
