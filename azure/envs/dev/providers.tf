# We strongly recommend using the required_providers block to set the
# Azure Provider source and version being used
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
    }
  }
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  features {
    resource_group {
      # Destroy deletes the RG with everything inside, including the things Azure made by itself (like that ContainerInsights solution).
      prevent_deletion_if_contains_resources = false
    }
    log_analytics_workspace {
      # The workspace is deleted for real, not kept 14 days, so the next apply starts clean.
      permanently_delete_on_destroy = true
    }
  }
}

