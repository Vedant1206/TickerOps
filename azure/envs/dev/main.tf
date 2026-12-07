# Create a resource group
resource "azurerm_resource_group" "resource_group" {
  name     = "tickerops-dev-rg"
  location = "canadacentral"
}

