data "azurerm_private_dns_zone" "dns_zone" {
  count               = var.external_resource_group_name != null ? 1 : 0
  name                = var.dns_zone_name
  resource_group_name = var.external_resource_group_name
}

resource "azurerm_private_dns_zone" "dns_zone" {
  count               = var.external_resource_group_name == null ? 1 : 0
  name                = var.dns_zone_name
  resource_group_name = var.resource_group_name
  tags                = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_private_dns_zone_virtual_network_link" "dns_vnet_links" {
  for_each              = var.vnets
  name                  = "vnet-${each.key}"
  resource_group_name   = coalesce(var.external_resource_group_name, var.resource_group_name)
  private_dns_zone_name = var.dns_zone_name
  virtual_network_id    = each.value
  registration_enabled  = false
  tags                  = var.tags
  depends_on            = [azurerm_private_dns_zone.dns_zone]
  lifecycle {
    ignore_changes = [name, tags["ResourceCreatedOn"]]
  }
}
