terraform {
  backend "azurerm" {
    resource_group_name  = "rg-kyc-tfstate"
    storage_account_name = "stkyctfstate7391"
    container_name       = "tfstate"
    key                  = "persistent.tfstate"
    use_azuread_auth     = true
  }
}