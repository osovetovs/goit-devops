resource "helm_release" "monitoring" {
  name             = "goit-monitoring"
  namespace        = var.namespace
  create_namespace = true

  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  version    = var.chart_version

  wait        = true
  timeout     = 1200
  max_history = 3

  values = [
    file("${path.module}/values.yaml")
  ]
}
