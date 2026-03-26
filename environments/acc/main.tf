terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }

  # Descomente após criar o Storage Account para o state remoto
  # backend "azurerm" {
  #   resource_group_name  = "PeopleIO-ACC"
  #   storage_account_name = "peopleiostatetfacc"
  #   container_name       = "tfstate"
  #   key                  = "acc.terraform.tfstate"
  # }
}

provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = true
    }
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  subscription_id = var.subscription_id
}

resource "azurerm_resource_group" "main" {
  name     = "PeopleIO-ACC"
  location = var.location
  tags     = local.tags
}

# URL do Key Vault é previsível pelo nome — evita ciclo de dependência
locals {
  key_vault_url = "https://kv-peopleio-${var.environment}.vault.azure.net/"

  tags = {
    environment = var.environment
    project     = "PeopleIO"
    managed_by  = "terraform"
  }
}

# ── Monitoring ────────────────────────────────────────────────────────────────
module "monitoring" {
  source = "../../modules/monitoring"

  environment         = var.environment
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  alert_email         = var.alert_email
  tags                = local.tags
}

# ── App Service ───────────────────────────────────────────────────────────────
module "app_service" {
  source = "../../modules/app_service"

  environment                    = var.environment
  resource_group_name            = azurerm_resource_group.main.name
  location                       = var.location
  sku_name                       = var.app_service_sku
  always_on                      = false
  aspnetcore_environment         = "Acceptance"
  cors_allowed_origins           = [module.static_web_app.static_web_app_url]
  app_insights_connection_string = module.monitoring.app_insights_connection_string
  key_vault_url                  = local.key_vault_url
  tags                           = local.tags
}

# ── Key Vault (depende do app_service para obter o principal_id) ──────────────
module "key_vault" {
  source = "../../modules/key_vault"

  environment              = var.environment
  resource_group_name      = azurerm_resource_group.main.name
  location                 = var.location
  app_service_principal_id = module.app_service.principal_id
  tags                     = local.tags
}

# ── Storage ───────────────────────────────────────────────────────────────────
module "storage" {
  source = "../../modules/storage"

  environment         = var.environment
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  tags                = local.tags
}

# ── Document Intelligence ─────────────────────────────────────────────────────
module "document_intelligence" {
  source = "../../modules/document_intelligence"

  environment         = var.environment
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  sku_name            = "S0"
  tags                = local.tags
}

# ── Static Web App ────────────────────────────────────────────────────────────
module "static_web_app" {
  source = "../../modules/static_web_app"

  environment         = var.environment
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  tags                = local.tags
}

# ── Metric Alert (criado aqui para evitar ciclo entre app_service e monitoring)
resource "azurerm_monitor_metric_alert" "failed_requests" {
  name                = "alert-failed-requests-${var.environment}"
  resource_group_name = azurerm_resource_group.main.name
  scopes              = [module.app_service.app_service_id]
  description         = "Alerta quando requisições com falha excedem o limite"
  severity            = 2

  criteria {
    metric_namespace = "Microsoft.Web/sites"
    metric_name      = "Http5xx"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 10
  }

  window_size = "PT5M"
  frequency   = "PT1M"

  action {
    action_group_id = module.monitoring.action_group_id
  }

  tags = local.tags
}

# ── Resource Locks ────────────────────────────────────────────────────────────
# NOTA: locks requerem papel Owner na subscription.
# Se sua conta tiver apenas Contributor, adicione manualmente no portal:
#   Recurso → Locks → + Add → tipo "Delete"
#
# Descomente quando tiver permissão Owner:
#
# resource "azurerm_management_lock" "key_vault" {
#   name       = "lock-kv-peopleio-${var.environment}"
#   scope      = module.key_vault.key_vault_id
#   lock_level = "CanNotDelete"
#   notes      = "Protege o Key Vault contra deleção acidental"
# }
#
# resource "azurerm_management_lock" "storage" {
#   name       = "lock-storage-peopleio-${var.environment}"
#   scope      = module.storage.storage_account_id
#   lock_level = "CanNotDelete"
#   notes      = "Protege o Storage Account contra deleção acidental"
# }
