resource "azurerm_virtual_network" "vnet" {
  name                = "${var.vnet_name}${local.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = [var.vnet_address_space]
  tags                = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_network_security_group" "nsg" {
  name                = "${var.vnet_name}-nsg${local.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_network_watcher_flow_log" "nwfl" {
  name                 = "${var.vnet_name}-nwfl${local.suffix}"
  location             = var.location
  resource_group_name  = var.network_watcher_rg_name
  network_watcher_name = var.network_watcher_name
  target_resource_id   = azurerm_network_security_group.nsg.id
  storage_account_id   = var.vpc_flow_logs_storage_id
  enabled              = true
  version              = "2"
  retention_policy {
    enabled = true
    days    = 90
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_network_security_rule" "nsg_ingress_https_rule" {
  count                       = length(var.lb_ips)
  name                        = "IN_K8S_LB_HTTPS_${var.lb_ips[count.index]}"
  priority                    = 700 + count.index
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "*"
  destination_address_prefix  = var.lb_ips[count.index]
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

resource "azurerm_network_security_rule" "nsg_ingress_vnet_rule" {
  name                        = "IN_VNET"
  priority                    = 1000
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  source_address_prefix       = "VirtualNetwork"
  destination_port_range      = "*"
  destination_address_prefix  = "VirtualNetwork"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

resource "azurerm_network_security_rule" "nsg_egress_allow_dns_tcp" {
  name                        = "OUT_DNS_TCP"
  priority                    = 1000
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "53"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

resource "azurerm_network_security_rule" "nsg_egress_allow_dns_udp" {
  name                        = "OUT_DNS_UDP"
  priority                    = 1050
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Udp"
  source_port_range           = "*"
  destination_port_range      = "53"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

resource "azurerm_network_security_rule" "nsg_egress_allow_http" {
  name                        = "OUT_HTTP"
  priority                    = 1100
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "80"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

resource "azurerm_network_security_rule" "nsg_egress_allow_ntp" {
  name                        = "OUT_NTP"
  priority                    = 1200
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Udp"
  source_port_range           = "*"
  destination_port_range      = "123"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

resource "azurerm_network_security_rule" "nsg_egress_allow_https" {
  name                        = "OUT_HTTPS"
  priority                    = 1300
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

resource "azurerm_network_security_rule" "nsg_egress_allow_smtps" {
  count                        = var.enable_egress_smtp ? 1 : 0
  name                         = "OUT_SMTPS"
  priority                     = 1400
  direction                    = "Outbound"
  access                       = "Allow"
  protocol                     = "Tcp"
  source_port_range            = "*"
  destination_port_range       = "465"
  source_address_prefix        = "*"
  destination_address_prefixes = local.sendgrid_ip_ranges
  resource_group_name          = var.resource_group_name
  network_security_group_name  = azurerm_network_security_group.nsg.name
}

resource "azurerm_network_security_rule" "nsg_egress_allow_smtp" {
  count                        = var.enable_egress_smtp ? 1 : 0
  name                         = "OUT_SMTP"
  priority                     = 1450
  direction                    = "Outbound"
  access                       = "Allow"
  protocol                     = "Tcp"
  source_port_range            = "*"
  destination_port_range       = "587"
  source_address_prefix        = "*"
  destination_address_prefixes = local.sendgrid_ip_ranges
  resource_group_name          = var.resource_group_name
  network_security_group_name  = azurerm_network_security_group.nsg.name
}

resource "azurerm_network_security_rule" "nsg_egress_allow_splunk" {
  name                        = "OUT_SPLUNK"
  priority                    = 1500
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "9997"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

resource "azurerm_network_security_rule" "nsg_egress_allow_region" {
  for_each                    = toset(var.whitelist_regions)
  name                        = "OUT-AZURE-${upper(each.value)}"
  priority                    = 4000 + index(var.whitelist_regions, each.value)
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "AzureCloud.${each.value}"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

resource "azurerm_network_security_rule" "nsg_egress_allow_vnet" {
  name                        = "AllowVnetOutBound"
  priority                    = 4094
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "VirtualNetwork"
  destination_address_prefix  = "VirtualNetwork"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

# Required by Accenture
resource "azurerm_network_security_rule" "nsg_egress_deny_all" {
  name                        = "DenyAllOutBound"
  priority                    = 4096
  direction                   = "Outbound"
  access                      = "Deny"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "*"
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg.name
}

resource "azurerm_nat_gateway" "nat-gw" {
  count               = var.nat_gateway_public_ip_id != null ? 1 : 0
  name                = "${var.vnet_name}-nat${local.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = "Standard"
  tags                = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_virtual_network_gateway" "vpn-gw" {
  count               = var.vpn_gateway_public_ip_id != null ? 1 : 0
  name                = "${var.vnet_name}-vpn${local.suffix}"
  location            = var.location
  resource_group_name = var.resource_group_name
  type                = "Vpn"
  sku                 = "VpnGw1"
  generation          = "Generation1"
  vpn_type            = "RouteBased"
  active_active       = false
  enable_bgp          = false
  ip_configuration {
    name                          = "default"
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.vpn_gateway_public_ip_id
    subnet_id                     = azurerm_subnet.subvpn.id
  }
  vpn_client_configuration {
    aad_tenant   = "https://login.microsoftonline.com/e0793d39-0939-496d-b129-198edd916feb/"
    aad_issuer   = "https://sts.windows.net/e0793d39-0939-496d-b129-198edd916feb/"
    aad_audience = "d24437be-eb03-4880-87ff-7266b1a91b96"
    address_space = [
      var.vpn_address_space
    ]
    vpn_auth_types = [
      "AAD"
    ]
    vpn_client_protocols = [
      "OpenVPN"
    ]
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_nat_gateway_public_ip_association" "nat-ip" {
  count                = var.nat_gateway_public_ip_id != null ? 1 : 0
  nat_gateway_id       = azurerm_nat_gateway.nat-gw[0].id
  public_ip_address_id = var.nat_gateway_public_ip_id
}

resource "azurerm_subnet" "subaks" {
  name                                          = "sub-aks"
  resource_group_name                           = var.resource_group_name
  virtual_network_name                          = azurerm_virtual_network.vnet.name
  address_prefixes                              = [local.aks_subnet]
  private_link_service_network_policies_enabled = false
  private_endpoint_network_policies             = "Disabled"
  lifecycle {
    ignore_changes = [address_prefixes]
  }
}

resource "azurerm_subnet" "subend" {
  name                                          = "sub-endpoint"
  resource_group_name                           = var.resource_group_name
  virtual_network_name                          = azurerm_virtual_network.vnet.name
  address_prefixes                              = [local.end_subnet]
  service_endpoints                             = ["Microsoft.Storage", "Microsoft.Sql", "Microsoft.KeyVault", "Microsoft.ServiceBus", "Microsoft.ContainerRegistry"]
  private_link_service_network_policies_enabled = true
  private_endpoint_network_policies             = "Disabled"
  lifecycle {
    ignore_changes = [address_prefixes]
  }
}

resource "azurerm_subnet" "submgt" {
  name                                          = "sub-management"
  resource_group_name                           = var.resource_group_name
  virtual_network_name                          = azurerm_virtual_network.vnet.name
  address_prefixes                              = [local.mgt_subnet]
  private_link_service_network_policies_enabled = true
  private_endpoint_network_policies             = "Enabled"
  lifecycle {
    ignore_changes = [address_prefixes]
  }
}

resource "azurerm_subnet" "subvpn" {
  name                                          = "GatewaySubnet"
  resource_group_name                           = var.resource_group_name
  virtual_network_name                          = azurerm_virtual_network.vnet.name
  address_prefixes                              = [local.vpn_subnet]
  private_link_service_network_policies_enabled = true
  private_endpoint_network_policies             = "Enabled"
  lifecycle {
    ignore_changes = [address_prefixes]
  }
}

resource "azurerm_subnet_nat_gateway_association" "nataks" {
  count          = var.nat_gateway_public_ip_id != null ? 1 : 0
  subnet_id      = azurerm_subnet.subaks.id
  nat_gateway_id = azurerm_nat_gateway.nat-gw[0].id
}

resource "azurerm_subnet_nat_gateway_association" "natmgt" {
  count          = var.nat_gateway_public_ip_id != null ? 1 : 0
  subnet_id      = azurerm_subnet.submgt.id
  nat_gateway_id = azurerm_nat_gateway.nat-gw[0].id
}

resource "azurerm_subnet_nat_gateway_association" "natend" {
  count          = var.nat_gateway_public_ip_id != null ? 1 : 0
  subnet_id      = azurerm_subnet.subend.id
  nat_gateway_id = azurerm_nat_gateway.nat-gw[0].id
}

resource "azurerm_subnet_network_security_group_association" "subaks" {
  subnet_id                 = azurerm_subnet.subaks.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

resource "azurerm_subnet_network_security_group_association" "submgt" {
  subnet_id                 = azurerm_subnet.submgt.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

resource "azurerm_subnet_network_security_group_association" "subend" {
  subnet_id                 = azurerm_subnet.subend.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

resource "azurerm_monitor_diagnostic_setting" "nsg_diag" {
  name               = "${var.vnet_name}-nsg-diag${local.suffix}"
  target_resource_id = azurerm_network_security_group.nsg.id
  storage_account_id = var.vpc_flow_logs_storage_id
  enabled_log {
    category_group = "allLogs"
  }
}
