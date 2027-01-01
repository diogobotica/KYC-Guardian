resource "azurerm_virtual_network" "hub" {
  name                = "vnet-kyc-hub"
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = ["10.0.0.0/16"]
  tags                = var.tags
}

resource "azurerm_virtual_network" "spoke" {
  name                = "vnet-kyc-spoke"
  resource_group_name = var.resource_group_name
  location            = var.location
  address_space       = ["10.1.0.0/16"]
  tags                = var.tags
}