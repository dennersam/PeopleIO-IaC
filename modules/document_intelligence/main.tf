resource "azurerm_cognitive_account" "this" {
  name                = "peopleio-doc-validation-${var.environment}"
  resource_group_name = var.resource_group_name
  location            = var.location
  kind                = "FormRecognizer"
  sku_name            = var.sku_name

  tags = var.tags
}
