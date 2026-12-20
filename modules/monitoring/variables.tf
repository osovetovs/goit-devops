variable "namespace" {
  description = "Monitoring namespace"
  type        = string
  default     = "monitoring"
}

variable "chart_version" {
  description = "Prometheus stack Helm chart version"
  type        = string
}
