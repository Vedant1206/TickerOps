output "app_client_id" {
  value       = azurerm_user_assigned_identity.app.client_id
  description = "The client ID of the user-assigned identity for the app"
}

output "tenant_id" {
  value       = data.azurerm_client_config.current.tenant_id
  description = "The tenant ID of the Azure Active Directory"
}