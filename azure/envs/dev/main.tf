# Create a resource group
resource "azurerm_resource_group" "resource_group" {
  name     = "tickerops-dev-rg"
  location = "canadacentral"
}

module "network" {
  source              = "../../modules/network"
  name                = "tickerops-dev"
  resource_group_name = azurerm_resource_group.resource_group.name
  location            = azurerm_resource_group.resource_group.location
  vnet_cidr           = "10.0.0.0/16"
}

module "acr" {
  source              = "../../modules/acr"
  name                = "tickeropsdevvp1206"
  resource_group_name = azurerm_resource_group.resource_group.name
  location            = azurerm_resource_group.resource_group.location
}

module "keyvault" {
  source              = "../../modules/keyvault"
  name                = "tickerops-dev-kv-vp1206"
  resource_group_name = azurerm_resource_group.resource_group.name
  location            = azurerm_resource_group.resource_group.location
}

data "azurerm_client_config" "current" {}

resource "azurerm_role_assignment" "me_kv_secrets_officer" {
  scope                = module.keyvault.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

resource "azurerm_user_assigned_identity" "app" {
  name                = "tickerops-dev-app-id"
  resource_group_name = azurerm_resource_group.resource_group.name
  location            = azurerm_resource_group.resource_group.location
}
