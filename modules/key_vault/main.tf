data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "this" {
  name                       = "kv-peopleio-${var.environment}"
  resource_group_name        = var.resource_group_name
  location                   = var.location
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  soft_delete_retention_days = 7
  purge_protection_enabled   = true
  enable_rbac_authorization  = true

  network_acls {
    default_action = "Allow"
    bypass         = "AzureServices"
  }

  tags = var.tags
}

# NOTA: role assignments requerem papel Owner na subscription.
# Se sua conta tiver apenas Contributor, configure manualmente no portal:
#   Key Vault → Access control (IAM) → Add role assignment
#   - "Key Vault Secrets User"   → Managed Identity do App Service
#   - "Key Vault Secrets Officer" → sua conta (para adicionar segredos)
#
# Descomente os blocos abaixo quando tiver permissão Owner:
#
# resource "azurerm_role_assignment" "app_service_secrets_user" {
#   scope                = azurerm_key_vault.this.id
#   role_definition_name = "Key Vault Secrets User"
#   principal_id         = var.app_service_principal_id
# }
#
# resource "azurerm_role_assignment" "terraform_secrets_officer" {
#   scope                = azurerm_key_vault.this.id
#   role_definition_name = "Key Vault Secrets Officer"
#   principal_id         = data.azurerm_client_config.current.object_id
# }
