resource "azurerm_private_endpoint" "sqllink" {
  name                = var.srv_name
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.endpoint_subnet_id
  private_service_connection {
    name                           = var.srv_name
    private_connection_resource_id = var.srv_id
    subresource_names              = var.subresource_names
    is_manual_connection           = false
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [name, private_service_connection[0].name, tags["ResourceCreatedOn"]]
  }
}

data "azurerm_private_endpoint_connection" "private-ip" {
  name                = azurerm_private_endpoint.sqllink.name
  resource_group_name = var.resource_group_name
}

resource "azurerm_private_dns_a_record" "arecord" {
  name                = var.srv_name
  zone_name           = var.dns_zone_name
  resource_group_name = var.dns_resource_group_name
  ttl                 = 300
  records             = [data.azurerm_private_endpoint_connection.private-ip.private_service_connection[0].private_ip_address]
  tags                = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}
