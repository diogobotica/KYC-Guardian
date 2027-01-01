locals {
  tags = {
    lifecycle = "ephemeral"
    release   = "v0"
    project   = "kyc-guardian"
  }
}

resource "azurerm_resource_group" "session" {
  name     = "rg-kyc-session-net"
  location = var.location

  tags = local.tags
}

module "network" {
  source              = "../modules/network-hub-spoke"
  resource_group_name = azurerm_resource_group.session.name
  location            = var.location
  tags                = local.tags
}