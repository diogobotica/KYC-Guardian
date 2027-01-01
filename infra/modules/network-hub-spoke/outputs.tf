output "firewall_subnet_id" {
  value = azurerm_subnet.firewall.id
}

output "aks_subnet_id" {
  value = azurerm_subnet.aks.id
}

output "pe_subnet_id" {
  value = azurerm_subnet.pe.id
}

output "firewall_mgmt_subnet_id" {
  value = azurerm_subnet.firewall_mgmt.id
}