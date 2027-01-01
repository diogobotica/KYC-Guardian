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

module "firewall" {
  source              = "../modules/firewall"
  resource_group_name = azurerm_resource_group.session.name
  location            = var.location
  tags                = local.tags
  subnet_id           = module.network.firewall_subnet_id
  mgmt_subnet_id      = module.network.firewall_mgmt_subnet_id
  count               = var.enable_firewall ? 1 : 0
  aks_subnet_id       = module.network.aks_subnet_id
}
