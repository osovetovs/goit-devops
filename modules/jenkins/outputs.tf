output "release_name" {
  value = helm_release.jenkins.name
}

output "namespace" {
  value = helm_release.jenkins.namespace
}

output "status" {
  value = helm_release.jenkins.status
}

output "url" {
  value = "http://localhost:8080"
}

output "admin_password_command" {
  value = "kubectl get secret jenkins -n ${var.namespace} -o jsonpath='{.data.jenkins-admin-password}' | base64 -d"
}
