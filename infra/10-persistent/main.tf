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

resource "azurerm_key_vault" "keyvault" {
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
resource "azurerm_storage_account" "data" {
  name                            = "stkycdata7391"
  resource_group_name             = azurerm_resource_group.persistent.name
  location                        = var.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  shared_access_key_enabled       = false
  allow_nested_items_to_be_public = false

  blob_properties {
    versioning_enabled = true
  }

  lifecycle {
    prevent_destroy = true
  }
  tags = local.tags
}

resource "azurerm_container_registry" "acr" {
  name                = "acrkyc7391"
  resource_group_name = azurerm_resource_group.persistent.name
  location            = var.location
  sku                 = "Basic"
  admin_enabled       = false
  lifecycle {
    prevent_destroy = true

  }
  tags = local.tags
}

resource "azurerm_log_analytics_workspace" "logs" {
  name                = "log-kyc"
  resource_group_name = azurerm_resource_group.persistent.name
  location            = var.location
  sku                 = "PerGB2018"
  retention_in_days   = 30
  daily_quota_gb      = 0.5
  tags                = local.tags
}

resource "azurerm_application_insights" "appi" {
  name                = "appi-kyc"
  resource_group_name = azurerm_resource_group.persistent.name
  location            = var.location
  application_type    = "web"
  workspace_id        = azurerm_log_analytics_workspace.logs.id
  tags                = local.tags
}

resource "azurerm_consumption_budget_subscription" "monthly" {
  name            = "budget-kyc"
  subscription_id = "/subscriptions/${data.azurerm_client_config.current.subscription_id}"
  amount          = 45
  time_grain      = "Monthly"
  time_period {
    start_date = "2027-01-01T00:00:00Z"
  }
  notification {
    operator       = "GreaterThanOrEqualTo"
    threshold      = 56
    contact_emails = [var.alert_email]
  }
  notification {
    operator       = "GreaterThanOrEqualTo"
    threshold      = 78
    contact_emails = [var.alert_email]
  }
  notification {
    operator       = "GreaterThanOrEqualTo"
    threshold      = 93
    contact_emails = [var.alert_email]
  }
}