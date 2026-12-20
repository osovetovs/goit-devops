resource "helm_release" "argocd" {
  name             = "argocd"
  namespace        = var.namespace
  create_namespace = true

  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  version    = var.chart_version

  wait        = true
  timeout     = 900
  max_history = 3

  values = [
    file("${path.module}/values.yaml")
  ]
}

resource "helm_release" "applications" {
  name      = "argocd-applications"
  namespace = var.namespace
  chart     = "${path.module}/charts"

  wait        = true
  timeout     = 300
  max_history = 3

  values = [
    file("${path.module}/charts/values.yaml"),
    yamlencode({
      repository = {
        url      = var.repo_url
        revision = var.target_revision
      }
    })
  ]

  depends_on = [
    helm_release.argocd
  ]
}
