resource "azurerm_service_plan" "this" {
  name                = "ASP-PeopleIO-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  os_type             = "Linux"
  sku_name            = var.sku_name

  tags = var.tags
}

resource "azurerm_linux_web_app" "this" {
  name                = "peopleio-api-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = azurerm_service_plan.this.id
  https_only = true

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on = var.always_on

    application_stack {
      dotnet_version = "8.0"
    }

    cors {
      allowed_origins = var.cors_allowed_origins
    }
  }

  app_settings = {
    ASPNETCORE_ENVIRONMENT                = var.aspnetcore_environment
    WEBSITE_RUN_FROM_PACKAGE              = "1"
    ApplicationInsights__ConnectionString = var.app_insights_connection_string
    KeyVault__Url                         = var.key_vault_url
  }

  logs {
    http_logs {
      file_system {
        retention_in_days = 7
        retention_in_mb   = 35
      }
    }
  }

  tags = var.tags
}
