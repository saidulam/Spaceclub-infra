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

module "peering_uks_use" {
  source                    = "../modules/peer"
  peering_name              = "uks-to-use-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rguk.name
  virtual_network_name      = module.network_uk.vnet_name
  remote_virtual_network_id = module.network_us.vnet_id
  allow_gateway_transit     = true
}

module "peering_uks_usc" {
  source                    = "../modules/peer"
  peering_name              = "uks-to-usc-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rguk.name
  virtual_network_name      = module.network_uk.vnet_name
  remote_virtual_network_id = module.network_us_dr.vnet_id
  allow_gateway_transit     = true
}

module "peering_uks_aue" {
  source                    = "../modules/peer"
  peering_name              = "uks-to-aue-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rguk.name
  virtual_network_name      = module.network_uk.vnet_name
  remote_virtual_network_id = module.network_au.vnet_id
  allow_gateway_transit     = true
}

module "peering_uks_aus" {
  source                    = "../modules/peer"
  peering_name              = "uks-to-aus-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rguk.name
  virtual_network_name      = module.network_uk.vnet_name
  remote_virtual_network_id = module.network_au_dr.vnet_id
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

module "peering_ukw_use" {
  source                    = "../modules/peer"
  peering_name              = "ukw-to-use-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgukdr.name
  virtual_network_name      = module.network_uk_dr.vnet_name
  remote_virtual_network_id = module.network_us.vnet_id
}

module "peering_ukw_usc" {
  source                    = "../modules/peer"
  peering_name              = "ukw-to-usc-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgukdr.name
  virtual_network_name      = module.network_uk_dr.vnet_name
  remote_virtual_network_id = module.network_us_dr.vnet_id
}

module "peering_ukw_aue" {
  source                    = "../modules/peer"
  peering_name              = "ukw-to-aue-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgukdr.name
  virtual_network_name      = module.network_uk_dr.vnet_name
  remote_virtual_network_id = module.network_au.vnet_id
}

module "peering_ukw_aus" {
  source                    = "../modules/peer"
  peering_name              = "ukw-to-aus-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgukdr.name
  virtual_network_name      = module.network_uk_dr.vnet_name
  remote_virtual_network_id = module.network_au_dr.vnet_id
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

module "peering_euw_use" {
  source                    = "../modules/peer"
  peering_name              = "euw-to-use-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeu.name
  virtual_network_name      = module.network_eu.vnet_name
  remote_virtual_network_id = module.network_us.vnet_id
}

module "peering_euw_usc" {
  source                    = "../modules/peer"
  peering_name              = "euw-to-usc-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeu.name
  virtual_network_name      = module.network_eu.vnet_name
  remote_virtual_network_id = module.network_us_dr.vnet_id
}

module "peering_euw_aue" {
  source                    = "../modules/peer"
  peering_name              = "euw-to-aue-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeu.name
  virtual_network_name      = module.network_eu.vnet_name
  remote_virtual_network_id = module.network_au.vnet_id
}

module "peering_euw_aus" {
  source                    = "../modules/peer"
  peering_name              = "euw-to-aus-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeu.name
  virtual_network_name      = module.network_eu.vnet_name
  remote_virtual_network_id = module.network_au_dr.vnet_id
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

module "peering_eun_use" {
  source                    = "../modules/peer"
  peering_name              = "eun-to-use-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeudr.name
  virtual_network_name      = module.network_eu_dr.vnet_name
  remote_virtual_network_id = module.network_us.vnet_id
}

module "peering_eun_usc" {
  source                    = "../modules/peer"
  peering_name              = "eun-to-usc-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeudr.name
  virtual_network_name      = module.network_eu_dr.vnet_name
  remote_virtual_network_id = module.network_us_dr.vnet_id
}

module "peering_eun_aue" {
  source                    = "../modules/peer"
  peering_name              = "eun-to-aue-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeudr.name
  virtual_network_name      = module.network_eu_dr.vnet_name
  remote_virtual_network_id = module.network_au.vnet_id
}

module "peering_eun_aus" {
  source                    = "../modules/peer"
  peering_name              = "eun-to-aus-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeudr.name
  virtual_network_name      = module.network_eu_dr.vnet_name
  remote_virtual_network_id = module.network_au_dr.vnet_id
}

module "peering_eun_acn" {
  source                    = "../modules/peer"
  peering_name              = "eun-to-acn-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgeudr.name
  virtual_network_name      = module.network_eu_dr.vnet_name
  remote_virtual_network_id = data.azurerm_virtual_network.acn_vnet.id
}

module "peering_use_uks" {
  source                    = "../modules/peer"
  peering_name              = "use-to-uks-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgus.name
  virtual_network_name      = module.network_us.vnet_name
  remote_virtual_network_id = module.network_uk.vnet_id
  use_remote_gateways       = true
}

module "peering_use_ukw" {
  source                    = "../modules/peer"
  peering_name              = "use-to-ukw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgus.name
  virtual_network_name      = module.network_us.vnet_name
  remote_virtual_network_id = module.network_uk_dr.vnet_id
}

module "peering_use_euw" {
  source                    = "../modules/peer"
  peering_name              = "use-to-euw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgus.name
  virtual_network_name      = module.network_us.vnet_name
  remote_virtual_network_id = module.network_eu.vnet_id
}

module "peering_use_eun" {
  source                    = "../modules/peer"
  peering_name              = "use-to-eun-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgus.name
  virtual_network_name      = module.network_us.vnet_name
  remote_virtual_network_id = module.network_eu_dr.vnet_id
}

module "peering_use_usc" {
  source                    = "../modules/peer"
  peering_name              = "use-to-usc-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgus.name
  virtual_network_name      = module.network_us.vnet_name
  remote_virtual_network_id = module.network_us_dr.vnet_id
}

module "peering_use_aue" {
  source                    = "../modules/peer"
  peering_name              = "use-to-aue-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgus.name
  virtual_network_name      = module.network_us.vnet_name
  remote_virtual_network_id = module.network_au.vnet_id
}

module "peering_use_aus" {
  source                    = "../modules/peer"
  peering_name              = "use-to-aus-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgus.name
  virtual_network_name      = module.network_us.vnet_name
  remote_virtual_network_id = module.network_au_dr.vnet_id
}

module "peering_use_acn" {
  source                    = "../modules/peer"
  peering_name              = "use-to-acn-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgus.name
  virtual_network_name      = module.network_us.vnet_name
  remote_virtual_network_id = data.azurerm_virtual_network.acn_vnet.id
}

module "peering_usc_uks" {
  source                    = "../modules/peer"
  peering_name              = "usc-to-uks-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgusdr.name
  virtual_network_name      = module.network_us_dr.vnet_name
  remote_virtual_network_id = module.network_uk.vnet_id
  use_remote_gateways       = true
}

module "peering_usc_ukw" {
  source                    = "../modules/peer"
  peering_name              = "usc-to-ukw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgusdr.name
  virtual_network_name      = module.network_us_dr.vnet_name
  remote_virtual_network_id = module.network_uk_dr.vnet_id
}

module "peering_usc_euw" {
  source                    = "../modules/peer"
  peering_name              = "usc-to-euw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgusdr.name
  virtual_network_name      = module.network_us_dr.vnet_name
  remote_virtual_network_id = module.network_eu.vnet_id
}

module "peering_usc_eun" {
  source                    = "../modules/peer"
  peering_name              = "usc-to-eun-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgusdr.name
  virtual_network_name      = module.network_us_dr.vnet_name
  remote_virtual_network_id = module.network_eu_dr.vnet_id
}

module "peering_usc_use" {
  source                    = "../modules/peer"
  peering_name              = "usc-to-use-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgusdr.name
  virtual_network_name      = module.network_us_dr.vnet_name
  remote_virtual_network_id = module.network_us.vnet_id
}

module "peering_usc_aue" {
  source                    = "../modules/peer"
  peering_name              = "usc-to-aue-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgusdr.name
  virtual_network_name      = module.network_us_dr.vnet_name
  remote_virtual_network_id = module.network_au.vnet_id
}

module "peering_usc_aus" {
  source                    = "../modules/peer"
  peering_name              = "usc-to-aus-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgusdr.name
  virtual_network_name      = module.network_us_dr.vnet_name
  remote_virtual_network_id = module.network_au_dr.vnet_id
}

module "peering_usc_acn" {
  source                    = "../modules/peer"
  peering_name              = "usc-to-acn-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgusdr.name
  virtual_network_name      = module.network_us_dr.vnet_name
  remote_virtual_network_id = data.azurerm_virtual_network.acn_vnet.id
}

module "peering_aue_uks" {
  source                    = "../modules/peer"
  peering_name              = "aue-to-uks-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgau.name
  virtual_network_name      = module.network_au.vnet_name
  remote_virtual_network_id = module.network_uk.vnet_id
  use_remote_gateways       = true
}

module "peering_aue_ukw" {
  source                    = "../modules/peer"
  peering_name              = "aue-to-ukw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgau.name
  virtual_network_name      = module.network_au.vnet_name
  remote_virtual_network_id = module.network_uk_dr.vnet_id
}

module "peering_aue_euw" {
  source                    = "../modules/peer"
  peering_name              = "aue-to-euw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgau.name
  virtual_network_name      = module.network_au.vnet_name
  remote_virtual_network_id = module.network_eu.vnet_id
}

module "peering_aue_eun" {
  source                    = "../modules/peer"
  peering_name              = "aue-to-eun-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgau.name
  virtual_network_name      = module.network_au.vnet_name
  remote_virtual_network_id = module.network_eu_dr.vnet_id
}

module "peering_aue_use" {
  source                    = "../modules/peer"
  peering_name              = "aue-to-use-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgau.name
  virtual_network_name      = module.network_au.vnet_name
  remote_virtual_network_id = module.network_us.vnet_id
}

module "peering_aue_usc" {
  source                    = "../modules/peer"
  peering_name              = "aue-to-usc-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgau.name
  virtual_network_name      = module.network_au.vnet_name
  remote_virtual_network_id = module.network_us_dr.vnet_id
}

module "peering_aue_aus" {
  source                    = "../modules/peer"
  peering_name              = "aue-to-aus-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgau.name
  virtual_network_name      = module.network_au.vnet_name
  remote_virtual_network_id = module.network_au_dr.vnet_id
}

module "peering_aue_acn" {
  source                    = "../modules/peer"
  peering_name              = "aue-to-acn-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgau.name
  virtual_network_name      = module.network_au.vnet_name
  remote_virtual_network_id = data.azurerm_virtual_network.acn_vnet.id
}

module "peering_aus_uks" {
  source                    = "../modules/peer"
  peering_name              = "aus-to-uks-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgaudr.name
  virtual_network_name      = module.network_au_dr.vnet_name
  remote_virtual_network_id = module.network_uk.vnet_id
  use_remote_gateways       = true
}

module "peering_aus_ukw" {
  source                    = "../modules/peer"
  peering_name              = "aus-to-ukw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgaudr.name
  virtual_network_name      = module.network_au_dr.vnet_name
  remote_virtual_network_id = module.network_uk_dr.vnet_id
}

module "peering_aus_euw" {
  source                    = "../modules/peer"
  peering_name              = "aus-to-euw-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgaudr.name
  virtual_network_name      = module.network_au_dr.vnet_name
  remote_virtual_network_id = module.network_eu.vnet_id
}

module "peering_aus_eun" {
  source                    = "../modules/peer"
  peering_name              = "aus-to-eun-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgaudr.name
  virtual_network_name      = module.network_au_dr.vnet_name
  remote_virtual_network_id = module.network_eu_dr.vnet_id
}

module "peering_aus_use" {
  source                    = "../modules/peer"
  peering_name              = "aus-to-use-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgaudr.name
  virtual_network_name      = module.network_au_dr.vnet_name
  remote_virtual_network_id = module.network_us.vnet_id
}

module "peering_aus_usc" {
  source                    = "../modules/peer"
  peering_name              = "aus-to-usc-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgaudr.name
  virtual_network_name      = module.network_au_dr.vnet_name
  remote_virtual_network_id = module.network_us_dr.vnet_id
}

module "peering_aus_aue" {
  source                    = "../modules/peer"
  peering_name              = "aus-to-aue-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgaudr.name
  virtual_network_name      = module.network_au_dr.vnet_name
  remote_virtual_network_id = module.network_au.vnet_id
}

module "peering_aus_acn" {
  source                    = "../modules/peer"
  peering_name              = "aus-to-acn-${local.short_suffix}"
  resource_group_name       = azurerm_resource_group.rgaudr.name
  virtual_network_name      = module.network_au_dr.vnet_name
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

module "peering_acn_use" {
  source                    = "../modules/peer"
  peering_name              = "acn-to-use-${local.short_suffix}"
  resource_group_name       = var.acn_vnet_rg
  virtual_network_name      = var.acn_vnet_name
  remote_virtual_network_id = module.network_us.vnet_id
}

module "peering_acn_usc" {
  source                    = "../modules/peer"
  peering_name              = "acn-to-usc-${local.short_suffix}"
  resource_group_name       = var.acn_vnet_rg
  virtual_network_name      = var.acn_vnet_name
  remote_virtual_network_id = module.network_us_dr.vnet_id
}

module "peering_acn_aue" {
  source                    = "../modules/peer"
  peering_name              = "acn-to-aue-${local.short_suffix}"
  resource_group_name       = var.acn_vnet_rg
  virtual_network_name      = var.acn_vnet_name
  remote_virtual_network_id = module.network_au.vnet_id
}

module "peering_acn_aus" {
  source                    = "../modules/peer"
  peering_name              = "acn-to-aus-${local.short_suffix}"
  resource_group_name       = var.acn_vnet_rg
  virtual_network_name      = var.acn_vnet_name
  remote_virtual_network_id = module.network_au_dr.vnet_id
}
