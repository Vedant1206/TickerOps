variable "name" {
  type        = string
  description = "3–24 chars, letters, numbers and hyphens, globally unique"
}

variable "resource_group_name" {
  type        = string
  description = "Name of the Azure resource group"
}
variable "location" {
  type        = string
  description = "Azure region for the resources"
}