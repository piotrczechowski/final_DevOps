variable "chart_version" {
  type = string
  default = "5.46.0"
}

variable "namespace" {
  type = string
  default = "argocd"
}

variable "repo_url" {
  type = string
  default = "https://github.com/argoproj/argo-cd"
}