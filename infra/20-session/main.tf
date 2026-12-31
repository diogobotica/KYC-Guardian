resource "azurerm_resource_group" "session" {
  name     = "rg-kyc-session"
  location = var.location

  tags = {
    lifecycle = "ephemeral"
    release   = "v0"
    project   = "kyc-guardian"
  }
}