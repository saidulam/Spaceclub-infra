output "zone_id" {
  value = length(azurerm_private_dns_zone.dns_zone) > 0 ? azurerm_private_dns_zone.dns_zone[0].id : data.azurerm_private_dns_zone.dns_zone[0].id
}

output "zone_name" {
  value = var.dns_zone_name
}
