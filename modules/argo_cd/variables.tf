variable "namespace" {
  type    = string
  default = "argocd"
}

variable "chart_version" {
  type    = string
  default = "10.20.12"
}

variable "repo_url" {
  type    = string
  default = "https://github.com/osovetovs/goit-devops-gitops.git"
}

variable "target_revision" {
  type    = string
  default = "main"
}
