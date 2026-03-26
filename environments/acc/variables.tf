variable "subscription_id" {
  type        = string
  description = "Azure Subscription ID"
}

variable "environment" {
  type        = string
  description = "Nome curto do ambiente (acc, prod)"
}

variable "location" {
  type        = string
  description = "Região Azure"
  default     = "eastus2"
}

variable "app_service_sku" {
  type        = string
  description = "SKU do App Service Plan (B1, B2, P1v3, etc.)"
  default     = "B1"
}

variable "alert_email" {
  type        = string
  description = "E-mail para alertas do Application Insights"
}
