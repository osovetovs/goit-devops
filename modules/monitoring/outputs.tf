output "status" {
  description = "Monitoring deployment status"
  value       = helm_release.monitoring.status
}

output "grafana_url" {
  description = "Grafana URL after port forwarding"
  value       = "http://localhost:3000"
}

output "namespace" {
  description = "Monitoring namespace"
  value       = helm_release.monitoring.namespace
}
