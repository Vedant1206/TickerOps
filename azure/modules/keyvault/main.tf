# reads who you're logged in as (tenant, your user ID). A data block reads something that already exists and creates nothing.
data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "main" {
  name                       = var.name
  resource_group_name        = var.resource_group_name
  location                   = var.location
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true  # access is controlled by roles
  soft_delete_retention_days = 7     #a deleted vault goes into a "recycle bin" for 7 days, which is the minimum
  purge_protection_enabled   = false # can empty that bin straight away. Prod would set it to true, but dev needs clean destroys.

}
