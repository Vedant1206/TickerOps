output "vnet_id" {
  value       = azurerm_virtual_network.main.id
  description = "The ID of the virtual network"
}
output "aks_subnet_id" {
  value       = azurerm_subnet.aks.id
  description = "The ID of the AKS subnet"
}
output "other_subnet_id" {
  value       = azurerm_subnet.other.id
  description = "The ID of the other subnet"
}