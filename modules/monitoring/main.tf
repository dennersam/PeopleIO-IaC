resource "azurerm_log_analytics_workspace" "this" {
  name                = "law-peopleio-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "PerGB2018"
  retention_in_days   = 30

  tags = var.tags
}

resource "azurerm_application_insights" "this" {
  name                = "peopleio-api-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  workspace_id        = azurerm_log_analytics_workspace.this.id
  application_type    = "web"

  tags = var.tags
}

resource "azurerm_monitor_action_group" "email" {
  name                = "ag-peopleio-${var.environment}-email"
  resource_group_name = var.resource_group_name
  short_name          = "peopleio"

  email_receiver {
    name          = "admin"
    email_address = var.alert_email
  }

  tags = var.tags
}

