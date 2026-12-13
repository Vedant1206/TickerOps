output "name" {
  value       = azurerm_kubernetes_cluster.main.name
  description = "The name of the AKS cluster"
}
output "node_resource_group_name" {
  value       = azurerm_kubernetes_cluster.main.node_resource_group
  description = "The name of the resource group containing the AKS cluster's nodes"
}

output "kubelet_object_id" {
  value       = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
  description = "Principal ID of the node's identity (used to pull images)"
}

output "oidc_issuer_url" {
  value       = azurerm_kubernetes_cluster.main.oidc_issuer_url
  description = "The OIDC issuer URL for the AKS cluster. URL that issues ID cards to Pods"
}