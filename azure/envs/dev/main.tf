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

# Entra group: everyone in it is admin on the AKS cluster
resource "azuread_group" "aks_admins" {
  display_name     = "tickerops-dev-aks-admins"
  security_enabled = true
  members          = [data.azurerm_client_config.current.object_id]
}

resource "azurerm_user_assigned_identity" "app" {
  name                = "tickerops-dev-app-id"
  resource_group_name = azurerm_resource_group.resource_group.name
  location            = azurerm_resource_group.resource_group.location
}

resource "azurerm_role_assignment" "app_acr_pull" {
  scope                = module.acr.id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
}

resource "azurerm_role_assignment" "app_kv_secrets_user" {
  scope                = module.keyvault.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.app.principal_id
}
resource "azurerm_federated_identity_credential" "app" {
  name                      = "tickerops-dev-app-fic"
  user_assigned_identity_id = azurerm_user_assigned_identity.app.id
  issuer                    = module.aks.oidc_issuer_url
  subject                   = "system:serviceaccount:tickerops-dev:tickerops-app"
  audience                  = ["api://AzureADTokenExchange"]
}

module "aks" {
  source                     = "../../modules/aks"
  name                       = "tickerops-dev-aks"
  resource_group_name        = azurerm_resource_group.resource_group.name
  location                   = azurerm_resource_group.resource_group.location
  subnet_id                  = module.network.aks_subnet_id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  admin_group_object_ids     = [azuread_group.aks_admins.object_id]
}

resource "azurerm_role_assignment" "aks_acr_pull" {
  scope                = module.acr.id
  role_definition_name = "AcrPull"
  principal_id         = module.aks.kubelet_object_id
}

resource "azurerm_log_analytics_workspace" "main" {
  name                = "tickerops-dev-law"
  location            = azurerm_resource_group.resource_group.location
  resource_group_name = azurerm_resource_group.resource_group.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}