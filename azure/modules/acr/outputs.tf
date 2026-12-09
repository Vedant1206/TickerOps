output "login_server" {
  value       = azurerm_container_registry.main.login_server
  description = "The login server of the container registry"
}
output "id" {
  value       = azurerm_container_registry.main.id
  description = "The ID of the container registry"
}