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