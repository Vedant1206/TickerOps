resource "azurerm_kubernetes_cluster" "main" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.name
  sku_tier            = "Free"

  # The cluster can hand out ID cards to Pods
  oidc_issuer_enabled = true

  # A Pod can swap that card for the app badge/ simlar to ECS task role
  workload_identity_enabled = true

  default_node_pool {
    name           = "system"
    node_count     = 1
    vm_size        = "Standard_D2als_v7"
    vnet_subnet_id = var.subnet_id
    # extra node added during an upgrade (Azure's default)
    upgrade_settings {
      max_surge = "10%"
    }
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    service_cidr        = "172.16.0.0/16"
    dns_service_ip      = "172.16.0.10"
  }
  node_provisioning_profile {
    mode = "Manual"
  }

  # Installs the CSI(Container Storage Interface) driver, which fetches secrets from Key Vault. It's a standard way to plug outside storage into a Pod as files.
  key_vault_secrets_provider {
    secret_rotation_enabled = false
  }
  # Installs the monitoring agent on the node. It collects container logs and sends them to the workspace.
  # Operations Management Suite now called container insights. It can be used to monitor the cluster and the containers running on it.
  oms_agent {
    log_analytics_workspace_id = var.log_analytics_workspace_id
  }

  # Azure's managed NGINX ingress controller ("application routing")
  # no custom domain name for now. It's required, so we pass an empty list.
  web_app_routing {
    dns_zone_ids = []
  }

  # kubectl users log in with their Entra ID account
  azure_active_directory_role_based_access_control {
    azure_rbac_enabled     = false
    tenant_id              = var.tenant_id
    admin_group_object_ids = var.admin_group_object_ids
  }
}

# Second node pool, only for our app. The system pool keeps Azure's own Pods.
resource "azurerm_kubernetes_cluster_node_pool" "apps" {
  name                  = "apps"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.main.id
  vm_size               = "Standard_D2als_v7"
  
  # autoscaler: Azure adds/removes nodes in this pool by itself
  auto_scaling_enabled = true
  min_count            = 0 # no app Pods → no node → no cost
  max_count            = 1 # 4 vCPU quota: system 1 + apps 1
  mode                 = "User"
  vnet_subnet_id       = var.subnet_id

  upgrade_settings {
    max_surge = "10%"
  }
}
