variable "aks_ingress_ip" {
  description = "Public IP of NGINX in AKS (kubectl get svc -n app-routing-system nginx)"
  type        = string
  default     = null # empty on first deploy (NGINX has no IP yet)
}