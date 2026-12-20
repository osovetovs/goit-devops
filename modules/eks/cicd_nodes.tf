resource "aws_eks_node_group" "cicd" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.cluster_name}-cicd"
  node_role_arn   = aws_iam_role.nodes.arn

  subnet_ids     = var.private_subnet_ids
  instance_types = ["m7i-flex.large"]
  capacity_type  = "ON_DEMAND"
  ami_type       = "AL2023_x86_64_STANDARD"
  disk_size      = 30
  version        = var.cluster_version

  scaling_config {
    desired_size = 1
    min_size     = 1
    max_size     = 1
  }

  update_config {
    max_unavailable = 1
  }

  labels = {
    workload    = "cicd"
    environment = "development"
    project     = "goit-devops"
  }

  tags = {
    Name   = "${var.cluster_name}-cicd"
    Lesson = "8-9"
  }

  depends_on = [
    aws_iam_role_policy_attachment.nodes
  ]
}
