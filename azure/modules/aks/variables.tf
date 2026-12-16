variable "name" {
  type        = string
  description = "AKS cluster name"
}

variable "resource_group_name" {
  type        = string
  description = "Name of the Azure resource group"
}
variable "location" {
  type        = string
  description = "Azure region for the resources"
}

variable "subnet_id" {
  type        = string
  description = "ID of the subnet where the AKS cluster will be deployed"
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "Workspace where AKS sends logs"
}

variable "tenant_id" {
  description = "Entra tenant whose users can log in to kubectl"
  type        = string
}

variable "admin_group_object_ids" {
  description = "Entra groups whose members are cluster admin"
  type        = list(string)
}