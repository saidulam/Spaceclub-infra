output "vnet_id" {
  description = "VNET ID"
  value       = azurerm_virtual_network.vnet.id
}

output "vnet_name" {
  description = "VNET name"
  value       = azurerm_virtual_network.vnet.name
}

output "vnet_location" {
  description = "VNET location"
  value       = azurerm_virtual_network.vnet.location
}

output "aks_subnet_id" {
  description = "ID of AKS subnet"
  value       = azurerm_subnet.subaks.id
}

output "endpoint_subnet_id" {
  description = "ID of endpoint subnet"
  value       = azurerm_subnet.subend.id
}

output "vpn_subnet_id" {
  description = "ID of VPN subnet"
  value       = azurerm_subnet.subvpn.id
}

output "management_subnet_id" {
  description = "ID of management subnet"
  value       = azurerm_subnet.submgt.id
}

output "nsg_id" {
  description = "NSG ID"
  value       = azurerm_network_security_group.nsg.id
}
