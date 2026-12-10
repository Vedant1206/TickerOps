output "id" {
  value       = azurerm_key_vault.main.id
  description = "The ID of the key vault"
}

output "vault_uri" {
  value       = azurerm_key_vault.main.vault_uri
  description = "The URI of the key vault eg https://<name>.vault.azure.net/"
}