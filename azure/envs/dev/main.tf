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