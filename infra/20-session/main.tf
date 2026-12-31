resource "azurerm_resource_group" "session" {
    name = "rg-kyc-session"
    location = var.location
}