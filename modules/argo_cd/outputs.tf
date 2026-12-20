output "release_name" {
  value = helm_release.argocd.name
}

output "namespace" {
  value = helm_release.argocd.namespace
}

output "status" {
  value = helm_release.argocd.status
}

output "url" {
  value = "https://localhost:8081"
}

output "admin_password_command" {
  value = "kubectl get secret argocd-initial-admin-secret -n ${var.namespace} -o jsonpath='{.data.password}' | base64 -d"
}

output "application_status" {
  description = "Argo CD applications Helm release status"
  value       = helm_release.applications.status
}

output "gitops_repository" {
  description = "GitOps repository URL"
  value       = var.repo_url
}
