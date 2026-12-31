resource "azurerm_resource_group" "persistent" {
    name = "rg-kyc-persistent"
    location = var.location
}