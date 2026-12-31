resource "azurerm_resource_group" "persistent" {
  name     = "rg-kyc-persistent"
  location = var.location

  tags = {
    lifecycle = "persistent"
    release   = "v0"
    project   = "kyc-guardian"
  }
}