output "api_url" {
  description = "URL da API (backend)"
  value       = module.app_service.app_service_url
}

output "frontend_url" {
  description = "URL do frontend"
  value       = module.static_web_app.static_web_app_url
}

output "key_vault_url" {
  description = "URL do Key Vault (adicionar ao appsettings.Acceptance.json)"
  value       = module.key_vault.key_vault_url
}

output "document_intelligence_endpoint" {
  description = "Endpoint do Document Intelligence (adicionar ao Key Vault)"
  value       = module.document_intelligence.endpoint
}

output "storage_blob_endpoint" {
  description = "Endpoint do Blob Storage"
  value       = module.storage.primary_blob_endpoint
}

output "static_web_app_api_key" {
  description = "API Key do Static Web App (usar no GitHub Actions para deploy)"
  value       = module.static_web_app.api_key
  sensitive   = true
}
