resource "helm_release" "jenkins" {
  name             = "jenkins"
  namespace        = var.namespace
  create_namespace = true

  repository = "https://charts.jenkins.io"
  chart      = "jenkins"
  version    = var.chart_version

  wait        = true
  timeout     = 1200
  max_history = 3

  values = [
    file("${path.module}/values.yaml"),
    yamlencode({
      persistence = {
        storageClass = var.storage_class
      }
    })
  ]
}
