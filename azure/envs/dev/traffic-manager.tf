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
  target     = "tickerops-dev-vp1206.canadacentral.cloudapp.azure.com" # NGINX DNS name (nginx-controller.yaml)
  priority   = 20                                                      # 1 = use this first
}

# Endpoint 2: AWS (ALB) = the backup cloud
resource "azurerm_traffic_manager_external_endpoint" "aws" {
  count      = var.aws_alb_dns == null ? 0 : 1 # AWS not up → skip this endpoint
  name       = "aws"
  profile_id = azurerm_traffic_manager_profile.main.id
  target     = var.aws_alb_dns # ALB DNS name
  priority   = 10              # 2 = only used when priority 1 is down
}