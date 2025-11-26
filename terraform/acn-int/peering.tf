# Network peering

module "peering_uks_ukw" {
  source                    = "../modules/peer"
  peering_name              = "uks-to-ukw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rguk.name
  virtual_network_name      = module.network_uk.vnet_name
  remote_virtual_network_id = module.network_uk_dr.vnet_id
  allow_gateway_transit     = true
}

module "peering_uks_euw" {
  source                    = "../modules/peer"
  peering_name              = "uks-to-euw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rguk.name
  virtual_network_name      = module.network_uk.vnet_name
  remote_virtual_network_id = module.network_eu.vnet_id
  allow_gateway_transit     = true
}

module "peering_uks_eun" {
  source                    = "../modules/peer"
  peering_name              = "uks-to-eun-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rguk.name
  virtual_network_name      = module.network_uk.vnet_name
  remote_virtual_network_id = module.network_eu_dr.vnet_id
  allow_gateway_transit     = true
}

module "peering_uks_acn" {
  source                    = "../modules/peer"
  peering_name              = "uks-to-acn-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rguk.name
  virtual_network_name      = module.network_uk.vnet_name
  remote_virtual_network_id = data.azurerm_virtual_network.acn_vnet.id
}

module "peering_ukw_uks" {
  source                    = "../modules/peer"
  peering_name              = "ukw-to-uks-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgukdr.name
  virtual_network_name      = module.network_uk_dr.vnet_name
  remote_virtual_network_id = module.network_uk.vnet_id
  use_remote_gateways       = true
}

module "peering_ukw_euw" {
  source                    = "../modules/peer"
  peering_name              = "ukw-to-euw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgukdr.name
  virtual_network_name      = module.network_uk_dr.vnet_name
  remote_virtual_network_id = module.network_eu.vnet_id
}

module "peering_ukw_eun" {
  source                    = "../modules/peer"
  peering_name              = "ukw-to-eun-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgukdr.name
  virtual_network_name      = module.network_uk_dr.vnet_name
  remote_virtual_network_id = module.network_eu_dr.vnet_id
}

module "peering_ukw_acn" {
  source                    = "../modules/peer"
  peering_name              = "ukw-to-acn-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgukdr.name
  virtual_network_name      = module.network_uk_dr.vnet_name
  remote_virtual_network_id = data.azurerm_virtual_network.acn_vnet.id
}

module "peering_euw_uks" {
  source                    = "../modules/peer"
  peering_name              = "euw-to-uks-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeu.name
  virtual_network_name      = module.network_eu.vnet_name
  remote_virtual_network_id = module.network_uk.vnet_id
  use_remote_gateways       = true
}

module "peering_euw_ukw" {
  source                    = "../modules/peer"
  peering_name              = "euw-to-ukw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeu.name
  virtual_network_name      = module.network_eu.vnet_name
  remote_virtual_network_id = module.network_uk_dr.vnet_id
}

module "peering_euw_eun" {
  source                    = "../modules/peer"
  peering_name              = "euw-to-eun-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeu.name
  virtual_network_name      = module.network_eu.vnet_name
  remote_virtual_network_id = module.network_eu_dr.vnet_id
}

module "peering_euw_acn" {
  source                    = "../modules/peer"
  peering_name              = "euw-to-acn-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeu.name
  virtual_network_name      = module.network_eu.vnet_name
  remote_virtual_network_id = data.azurerm_virtual_network.acn_vnet.id
}

module "peering_eun_uks" {
  source                    = "../modules/peer"
  peering_name              = "eun-to-uks-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeudr.name
  virtual_network_name      = module.network_eu_dr.vnet_name
  remote_virtual_network_id = module.network_uk.vnet_id
  use_remote_gateways       = true
}

module "peering_eun_ukw" {
  source                    = "../modules/peer"
  peering_name              = "eun-to-ukw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeudr.name
  virtual_network_name      = module.network_eu_dr.vnet_name
  remote_virtual_network_id = module.network_uk_dr.vnet_id
}

module "peering_eun_euw" {
  source                    = "../modules/peer"
  peering_name              = "eun-to-euw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeudr.name
  virtual_network_name      = module.network_eu_dr.vnet_name
  remote_virtual_network_id = module.network_eu.vnet_id
}

module "peering_eun_acn" {
  source                    = "../modules/peer"
  peering_name              = "eun-to-acn-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeudr.name
  virtual_network_name      = module.network_eu_dr.vnet_name
  remote_virtual_network_id = data.azurerm_virtual_network.acn_vnet.id
}

module "peering_acn_uks" {
  source                    = "../modules/peer"
  peering_name              = "acn-to-uks-${local.short_suffix}"
  resource_group_name       = var.acn_vnet_rg
  virtual_network_name      = var.acn_vnet_name
  remote_virtual_network_id = module.network_uk.vnet_id
}

module "peering_acn_ukw" {
  source                    = "../modules/peer"
  peering_name              = "acn-to-ukw-${local.short_suffix}"
  resource_group_name       = var.acn_vnet_rg
  virtual_network_name      = var.acn_vnet_name
  remote_virtual_network_id = module.network_uk_dr.vnet_id
}

module "peering_acn_euw" {
  source                    = "../modules/peer"
  peering_name              = "acn-to-euw-${local.short_suffix}"
  resource_group_name       = var.acn_vnet_rg
  virtual_network_name      = var.acn_vnet_name
  remote_virtual_network_id = module.network_eu.vnet_id
}

module "peering_acn_eun" {
  source                    = "../modules/peer"
  peering_name              = "acn-to-eun-${local.short_suffix}"
  resource_group_name       = var.acn_vnet_rg
  virtual_network_name      = var.acn_vnet_name
  remote_virtual_network_id = module.network_eu_dr.vnet_id
}
