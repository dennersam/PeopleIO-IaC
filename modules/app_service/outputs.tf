output "app_service_name" {
  value = azurerm_linux_web_app.this.name
}

output "app_service_id" {
  value = azurerm_linux_web_app.this.id
}

output "app_service_url" {
  value = "https://${azurerm_linux_web_app.this.default_hostname}"
}

output "principal_id" {
  description = "Managed Identity principal ID (para Key Vault access)"
  value       = azurerm_linux_web_app.this.identity[0].principal_id
}

output "service_plan_id" {
  value = azurerm_service_plan.this.id
}
