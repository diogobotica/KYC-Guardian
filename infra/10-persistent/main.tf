locals {
  tags = {
    lifecycle = "persistent"
    release   = "v0"
    project   = "kyc-guardian"
  }
}
data "azurerm_client_config" "current" {}

resource "azurerm_resource_group" "persistent" {
  name     = "rg-kyc-persistent"
  location = var.location
  tags     = local.tags
}

resource "azurerm_key_vault" "key_vault" {
  name                       = "kv-kyc-7391"
  location                   = azurerm_resource_group.persistent.location
  resource_group_name        = azurerm_resource_group.persistent.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  purge_protection_enabled   = true
  lifecycle {
    prevent_destroy = true
  }
  tags = local.tags
}