# Traffic Manager = DNS that picks which cloud answers
resource "azurerm_traffic_manager_profile" "main" {
  name                   = "tickerops-dev-tm"
  resource_group_name    = azurerm_resource_group.resource_group.name
  traffic_routing_method = "Priority" # always use priority 1; if it's down, use priority 2

  dns_config {
    relative_name = "tickerops-dev-vp1206" # → tickerops-dev-vp1206.trafficmanager.net (must be unique worldwide)
    ttl           = 30                     # seconds a browser keeps the answer before asking again
  }

  monitor_config {
    protocol                     = "HTTP"
    port                         = 80
    path                         = "/health" # Traffic Manager calls this to check each cloud is alive
    interval_in_seconds          = 10
    timeout_in_seconds           = 5
    tolerated_number_of_failures = 2 # 2 failed checks in a row → marked down
  }
}

# Endpoint 1: Azure (AKS NGINX) = the main cloud
resource "azurerm_traffic_manager_external_endpoint" "aks" {
  name       = "aks"
  profile_id = azurerm_traffic_manager_profile.main.id
  target     = var.aks_ingress_ip                 # NGINX public IP
  priority   = 1                                  # 1 = use this first
  count      = var.aks_ingress_ip == null ? 0 : 1 # no IP → skip this endpoint
}