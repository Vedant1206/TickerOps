output "name" {
  value       = azurerm_kubernetes_cluster.main.name
  description = "The name of the AKS cluster"
}
output "node_resource_group_name" {
  value       = azurerm_kubernetes_cluster.main.node_resource_group
  description = "The name of the resource group containing the AKS cluster's nodes"
}