locals {
  short_suffix = substr(var.suffix, -1, -1)
  regions = [
    azurerm_resource_group.rguk.location,
    azurerm_resource_group.rgukdr.location,
    azurerm_resource_group.rgeu.location,
    azurerm_resource_group.rgeudr.location,
    azurerm_resource_group.rgus.location,
    azurerm_resource_group.rgusdr.location,
    azurerm_resource_group.rgau.location,
    azurerm_resource_group.rgaudr.location
  ]
  vnet_uk = {
    "${module.network_uk.vnet_location}-${local.short_suffix}" = module.network_uk.vnet_id
  }
  vnet_uk_dr = {
    "${module.network_uk_dr.vnet_location}-${local.short_suffix}" = module.network_uk_dr.vnet_id
  }
  vnet_eu = {
    "${module.network_eu.vnet_location}-${local.short_suffix}" = module.network_eu.vnet_id
  }
  vnet_eu_dr = {
    "${module.network_eu_dr.vnet_location}-${local.short_suffix}" = module.network_eu_dr.vnet_id
  }
  vnet_us = {
    "${module.network_us.vnet_location}-${local.short_suffix}" = module.network_us.vnet_id
  }
  vnet_us_dr = {
    "${module.network_us_dr.vnet_location}-${local.short_suffix}" = module.network_us_dr.vnet_id
  }
  vnet_au = {
    "${module.network_au.vnet_location}-${local.short_suffix}" = module.network_au.vnet_id
  }
  vnet_au_dr = {
    "${module.network_au_dr.vnet_location}-${local.short_suffix}" = module.network_au_dr.vnet_id
  }
  vnet_acn = {
    "acn-${local.short_suffix}" = data.azurerm_virtual_network.acn_vnet.id
  }
}
