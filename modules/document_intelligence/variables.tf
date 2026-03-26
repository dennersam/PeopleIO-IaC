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
  type        = string
  default     = "S0"
  description = "F0 = gratuito (limitado), S0 = pago por uso"
}

variable "tags" {
  type    = map(string)
  default = {}
}
