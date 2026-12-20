variable "namespace" {
  type    = string
  default = "jenkins"
}

variable "chart_version" {
  type    = string
  default = "5.15.19"
}

variable "storage_class" {
  type    = string
  default = "jenkins-gp3"
}
