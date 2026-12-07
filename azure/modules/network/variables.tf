variable "name" {
  type        = string
  description = "Name prefix for all resources, e.g. tickerops-dev"
}

variable "resource_group_name" {
  type        = string
  description = "Name of the Azure resource group"
}
variable "location" {
  type        = string
  description = "Azure region for the resources"
}
variable "vnet_cidr" {
  type        = string
  description = "CIDR block for the virtual network"
}