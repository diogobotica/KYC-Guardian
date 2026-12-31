locals {
  tags = {
    lifecycle = "persistent"
    release   = "v0"
    project   = "kyc-guardian"
  }
}

resource "azurerm_resource_group" "persistent" {
  name     = "rg-kyc-persistent"
  location = var.location
  tags     = local.tags
}