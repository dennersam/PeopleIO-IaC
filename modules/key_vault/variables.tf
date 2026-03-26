variable "environment" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "app_service_principal_id" {
  type        = string
  description = "Managed Identity principal ID do App Service"
}

variable "tags" {
  type    = map(string)
  default = {}
}
