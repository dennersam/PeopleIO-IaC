variable "environment" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "sku_name" {
  type    = string
  default = "B1"
}

variable "always_on" {
  type    = bool
  default = false
}

variable "aspnetcore_environment" {
  type    = string
  default = "Development"
}

variable "cors_allowed_origins" {
  type    = list(string)
  default = []
}

variable "app_insights_connection_string" {
  type      = string
  sensitive = true
}

variable "key_vault_url" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
