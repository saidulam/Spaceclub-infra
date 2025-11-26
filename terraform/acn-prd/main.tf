#region External Resources
data "azurerm_client_config" "current" {}

data "azurerm_virtual_network" "acn_vnet" {
  name                = var.acn_vnet_name
  resource_group_name = var.acn_vnet_rg
}
#endregion

#region Resource Groups
resource "azurerm_resource_group" "rguk" {
  name     = "az-uks-rg-${var.suffix}"
  location = "UK South"
  tags     = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_resource_group" "rgukdr" {
  name     = "az-ukw-rg-${var.suffix}"
  location = "UK West"
  tags     = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_resource_group" "rgeu" {
  name     = "az-euw-rg-${var.suffix}"
  location = "West Europe"
  tags     = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_resource_group" "rgeudr" {
  name     = "az-eun-rg-${var.suffix}"
  location = "North Europe"
  tags     = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_resource_group" "rgus" {
  name     = "az-use-rg-${var.suffix}"
  location = "East US 2"
  tags     = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_resource_group" "rgusdr" {
  name     = "az-usc-rg-${var.suffix}"
  location = "Central US"
  tags     = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_resource_group" "rgau" {
  name     = "az-aue-rg-${var.suffix}"
  location = "Australia East"
  tags     = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_resource_group" "rgaudr" {
  name     = "az-aus-rg-${var.suffix}"
  location = "Australia Southeast"
  tags     = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}
#endregion

#region Permissions
resource "azurerm_user_assigned_identity" "uaidentity" {
  resource_group_name = azurerm_resource_group.rguk.name
  location            = azurerm_resource_group.rguk.location
  name                = "az-uks-uai-${var.suffix}"
  tags                = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

# UAI - Contributor on Subscription
# UAI - Azure Service Bus Data Owner on Subscription
# UAI - Storage Blob Data Owner on Subscription
# UAI - Monitoring Metrics Publisher on Subscription
# UAI - AcrPull on Subscription

#endregion

#region Shared Resources
module "dns_zone_sql" {
  source              = "../modules/dns"
  dns_zone_name       = "privatelink.database.windows.net"
  resource_group_name = azurerm_resource_group.rguk.name
  vnets               = merge(local.vnet_uk, local.vnet_uk_dr, local.vnet_eu, local.vnet_eu_dr, local.vnet_us, local.vnet_us_dr, local.vnet_au, local.vnet_au_dr, local.vnet_acn)
  tags                = var.tags
}

module "dns_zone_vault" {
  source              = "../modules/dns"
  dns_zone_name       = "privatelink.vaultcore.azure.net"
  resource_group_name = azurerm_resource_group.rguk.name
  vnets               = merge(local.vnet_uk, local.vnet_uk_dr, local.vnet_eu, local.vnet_eu_dr, local.vnet_us, local.vnet_us_dr, local.vnet_au, local.vnet_au_dr, local.vnet_acn)
  tags                = var.tags
}

module "dns_zone_aks_uk" {
  source              = "../modules/dns"
  dns_zone_name       = "privatelink.uksouth.azmk8s.io"
  resource_group_name = azurerm_resource_group.rguk.name
  vnets               = merge(local.vnet_uk_dr, local.vnet_eu, local.vnet_eu_dr, local.vnet_us, local.vnet_us_dr, local.vnet_au, local.vnet_au_dr, local.vnet_acn)
  tags                = var.tags
}

module "dns_zone_aks_ukdr" {
  source              = "../modules/dns"
  dns_zone_name       = "privatelink.ukwest.azmk8s.io"
  resource_group_name = azurerm_resource_group.rguk.name
  vnets               = merge(local.vnet_uk, local.vnet_eu, local.vnet_eu_dr, local.vnet_us, local.vnet_us_dr, local.vnet_au, local.vnet_au_dr, local.vnet_acn)
  tags                = var.tags
}

module "dns_zone_aks_eu" {
  source              = "../modules/dns"
  dns_zone_name       = "privatelink.westeurope.azmk8s.io"
  resource_group_name = azurerm_resource_group.rguk.name
  vnets               = merge(local.vnet_uk, local.vnet_uk_dr, local.vnet_eu_dr, local.vnet_us, local.vnet_us_dr, local.vnet_au, local.vnet_au_dr, local.vnet_acn)
  tags                = var.tags
}

module "dns_zone_aks_us" {
  source              = "../modules/dns"
  dns_zone_name       = "privatelink.eastus2.azmk8s.io"
  resource_group_name = azurerm_resource_group.rguk.name
  vnets               = merge(local.vnet_uk, local.vnet_uk_dr, local.vnet_eu, local.vnet_eu_dr, local.vnet_us_dr, local.vnet_au, local.vnet_au_dr, local.vnet_acn)
  tags                = var.tags
}

module "dns_zone_aks_au" {
  source              = "../modules/dns"
  dns_zone_name       = "privatelink.australiaeast.azmk8s.io"
  resource_group_name = azurerm_resource_group.rguk.name
  vnets               = merge(local.vnet_uk, local.vnet_uk_dr, local.vnet_eu, local.vnet_eu_dr, local.vnet_us, local.vnet_us_dr, local.vnet_au_dr, local.vnet_acn)
  tags                = var.tags
}

module "acr" {
  source                  = "../modules/acr"
  cr_name                 = "acnyscazuksacr${local.short_suffix}"
  resource_group_name     = azurerm_resource_group.rguk.name
  resource_group_location = azurerm_resource_group.rguk.location
  geo_regions             = ["UK West"]
  tags                    = var.tags
}

resource "azurerm_log_analytics_workspace" "laworkspace" {
  name                = "az-uks-la-${var.suffix}"
  location            = azurerm_resource_group.rguk.location
  resource_group_name = azurerm_resource_group.rguk.name
  sku                 = "PerGB2018"
  retention_in_days   = 730
  tags                = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_application_insights" "appinsights" {
  name                = "az-uks-ai-${var.suffix}"
  location            = azurerm_resource_group.rguk.location
  resource_group_name = azurerm_resource_group.rguk.name
  workspace_id        = azurerm_log_analytics_workspace.laworkspace.id
  application_type    = "web"
  retention_in_days   = 730
  sampling_percentage = 100
  tags                = merge({ "hidden-link:Insights.Sourcemap.Storage" = jsonencode({ Uri = var.source_maps_uri }) }, var.tags)
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_monitor_workspace" "amworkspace" {
  name                = "az-uks-mw-${var.suffix}"
  location            = azurerm_resource_group.rguk.location
  resource_group_name = azurerm_resource_group.rguk.name
  tags                = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_storage_account" "strg" {
  name                            = "acnyscazukscontent${local.short_suffix}"
  location                        = azurerm_resource_group.rguk.location
  resource_group_name             = azurerm_resource_group.rguk.name
  account_tier                    = "Standard"
  account_replication_type        = "RAGRS"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
  blob_properties {
    delete_retention_policy {
      days = 30
    }
    container_delete_retention_policy {
      days = 30
    }
    cors_rule {
      allowed_headers    = ["*"]
      allowed_methods    = ["GET", "HEAD", "OPTIONS"]
      allowed_origins    = ["https://yscqp.b2clogin.com", "https://q.ysc.com", "https://login.microsoftonline.com"]
      exposed_headers    = ["*"]
      max_age_in_seconds = 200
    }
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_storage_container" "strg-cdn" {
  name                  = "cdn"
  container_access_type = "private"
  storage_account_id    = azurerm_storage_account.strg.id
}

resource "azurerm_storage_container" "strg-images" {
  name                  = "images"
  container_access_type = "private"
  storage_account_id    = azurerm_storage_account.strg.id
}

resource "azurerm_storage_container" "strg-lj" {
  name                  = "learning-journey"
  container_access_type = "private"
  storage_account_id    = azurerm_storage_account.strg.id
}

resource "azurerm_storage_container" "strg-login" {
  name                  = "login"
  container_access_type = "private"
  storage_account_id    = azurerm_storage_account.strg.id
}

resource "azurerm_storage_container" "strg-logo" {
  name                  = "logo"
  container_access_type = "private"
  storage_account_id    = azurerm_storage_account.strg.id
}

resource "azurerm_storage_container" "strg-maintenance" {
  name                  = "maintenance"
  container_access_type = "private"
  storage_account_id    = azurerm_storage_account.strg.id
}

resource "azurerm_storage_container" "strg-strata" {
  name                  = "strata"
  container_access_type = "private"
  storage_account_id    = azurerm_storage_account.strg.id
}

resource "azurerm_storage_container" "strg-thumbnail" {
  name                  = "thumbnail"
  container_access_type = "private"
  storage_account_id    = azurerm_storage_account.strg.id
}

resource "azurerm_security_center_storage_defender" "strg_av" {
  storage_account_id                     = azurerm_storage_account.strg.id
  override_subscription_settings_enabled = true
  sensitive_data_discovery_enabled       = false
  malware_scanning_on_upload_enabled     = false
}

resource "azurerm_servicebus_namespace" "svcbs" {
  name                = "acn-ysc-az-uks-sb-${local.short_suffix}"
  location            = azurerm_resource_group.rguk.location
  resource_group_name = azurerm_resource_group.rguk.name
  sku                 = "Standard"
  minimum_tls_version = "1.2"
  local_auth_enabled  = false
  tags                = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_servicebus_topic" "svcbs-cap" {
  name                         = "cap"
  status                       = "Active"
  namespace_id                 = azurerm_servicebus_namespace.svcbs.id
  support_ordering             = false
  express_enabled              = false
  partitioning_enabled         = false
  requires_duplicate_detection = false
  batched_operations_enabled   = true
}

module "key_vault" {
  source                     = "../modules/keyvault"
  key_vault_name             = "acn-ysc-az-uks-vlt-${local.short_suffix}"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.laworkspace.id
  location                   = azurerm_resource_group.rguk.location
  resource_group_name        = azurerm_resource_group.rguk.name
  tags                       = var.tags
}

module "endpoint_vault" {
  source                  = "../modules/endpoint"
  srv_id                  = module.key_vault.key_vault_id
  srv_name                = module.key_vault.key_vault_name
  location                = azurerm_resource_group.rguk.location
  resource_group_name     = azurerm_resource_group.rguk.name
  dns_resource_group_name = azurerm_resource_group.rguk.name
  dns_zone_name           = module.dns_zone_vault.zone_name
  subresource_names       = ["vault"]
  network_vnet_id         = module.network_uk.vnet_id
  endpoint_subnet_id      = module.network_uk.endpoint_subnet_id
  tags                    = var.tags
  depends_on              = [module.key_vault, module.dns_zone_vault]
}

module "alerts" {
  source                  = "../modules/alerts"
  env                     = var.env
  resource_group_location = azurerm_resource_group.rguk.location
  resource_group_name     = azurerm_resource_group.rguk.name
  app_insights_id         = azurerm_application_insights.appinsights.id
  availability_alerts     = true
  exceptions_alerts       = true
  tags                    = var.tags
}

# FrontDoor configuration
module "frontdoor" {
  source                     = "../modules/frontdoor"
  suffix                     = var.suffix
  resource_group_name        = azurerm_resource_group.rguk.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.laworkspace.id
  fd_whitelist_ips           = values(var.acn_vms)
  fd_env1_name               = "stg"
  fd_env1_url                = var.fd_stg_url
  fd_env1_tls_cert_name      = var.fd_stg_tls_cert_name
  fd_env1_key_vault_rg       = var.fd_stg_key_vault_rg
  fd_env1_key_vault_name     = var.fd_stg_key_vault_name
  fd_env1_pls1               = var.fd_stg_pls1
  fd_env1_pls1_rg            = var.fd_env1_pls1_rg
  fd_env1_pls1_location      = "uksouth"
  fd_env1_content_rg         = var.fd_stg_content_rg
  fd_env1_content_blob       = var.fd_stg_content_blob
  fd_env1_whitelist_cors     = var.fd_stg_whitelist_cors
  fd_env2_name               = "prd"
  fd_env2_url                = var.fd_prd_url
  fd_env2_tls_cert_name      = var.fd_prd_tls_cert_name
  fd_env2_key_vault_rg       = var.fd_prd_key_vault_rg
  fd_env2_key_vault_name     = var.fd_prd_key_vault_name
  fd_env2_pls1               = var.fd_prd_pls1
  fd_env2_pls1_rg            = "az-uks-rg-aks-${var.suffix}"
  fd_env2_pls1_location      = "uksouth"
  fd_env2_pls2               = var.fd_prd_pls2
  fd_env2_pls2_rg            = "az-ukw-rg-aks-${var.suffix}"
  fd_env2_pls2_location      = "uksouth"
  fd_env2_content_rg         = var.fd_prd_content_rg
  fd_env2_content_blob       = var.fd_prd_content_blob
  fd_env2_whitelist_cors     = var.fd_prd_whitelist_cors
  tags                       = var.tags
}
#endregion

#region UK South (Main) Resources
module "storage_uk_flow_logs" {
  source               = "../modules/storage-account"
  storage_account_name = "acnyscazuksvnetlogs${local.short_suffix}"
  access_tier          = "Cool"
  location             = azurerm_resource_group.rguk.location
  resource_group_name  = azurerm_resource_group.rguk.name
  delete_after_days    = 90
  tags                 = var.tags
}

resource "azurerm_public_ip" "pip_vpn_uk" {
  name                = "az-uks-pip-vpn-${var.suffix}"
  domain_name_label   = "az-uks-pip-vpn-${var.suffix}"
  reverse_fqdn        = "az-uks-pip-vpn-${var.suffix}.${azurerm_resource_group.rguk.location}.cloudapp.azure.com."
  resource_group_name = azurerm_resource_group.rguk.name
  location            = azurerm_resource_group.rguk.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = []
  tags                = var.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_public_ip" "pip_nat_uk" {
  name                = "az-uks-pip-nat-${var.suffix}"
  domain_name_label   = "az-uks-pip-nat-${var.suffix}"
  reverse_fqdn        = "az-uks-pip-nat-${var.suffix}.${azurerm_resource_group.rguk.location}.cloudapp.azure.com."
  resource_group_name = azurerm_resource_group.rguk.name
  location            = azurerm_resource_group.rguk.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = []
  tags                = var.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["ResourceCreatedOn"]]
  }
}

module "network_uk" {
  source                   = "../modules/network"
  location                 = azurerm_resource_group.rguk.location
  resource_group_name      = azurerm_resource_group.rguk.name
  network_watcher_name     = "NetworkWatcher_uksouth"
  network_watcher_rg_name  = "NetworkWatcherRG"
  vnet_name                = "az-uks-vnet"
  suffix                   = var.suffix
  vnet_address_space       = var.uk_vnet_address_space
  vpc_flow_logs_storage_id = module.storage_uk_flow_logs.storage_account_id
  nat_gateway_public_ip_id = azurerm_public_ip.pip_nat_uk.id
  vpn_gateway_public_ip_id = azurerm_public_ip.pip_vpn_uk.id
  vpn_address_space        = var.uk_vpn_address_space
  enable_egress_smtp       = true
  whitelist_regions        = local.regions
  tags                     = var.tags
}

module "sql_uk" {
  source                          = "../modules/sql"
  location                        = azurerm_resource_group.rguk.location
  resource_group_name             = azurerm_resource_group.rguk.name
  sql_srv_name                    = "acn-ysc-az-uks-sql01-${local.short_suffix}"
  administrator_login             = var.dbadmin
  administrator_login_password    = var.dbadmin_password
  administrator_azuread_username  = var.dbadmin_azuread_username
  administrator_azuread_object_id = var.dbadmin_azuread_object_id
  create_catalog                  = true
  source_base_tenant_db_id        = null
  source_catalog_db_id            = null
  failover_name                   = "acn-ysc-az-uk-sql01-${local.short_suffix}"
  failover_partner_id             = module.sql_uk_dr.sql_server_id
  pool_sku                        = 200
  pool_db_max_capacity            = 100
  log_analytics_workspace_id      = azurerm_log_analytics_workspace.laworkspace.id
  whitelist_ips                   = var.acn_vms
  tags                            = var.tags
}

module "endpoint_uk" {
  source                  = "../modules/endpoint"
  srv_id                  = module.sql_uk.sql_server_id
  srv_name                = module.sql_uk.sql_server_name
  location                = azurerm_resource_group.rguk.location
  resource_group_name     = azurerm_resource_group.rguk.name
  dns_resource_group_name = azurerm_resource_group.rguk.name
  dns_zone_name           = module.dns_zone_sql.zone_name
  subresource_names       = ["sqlServer"]
  network_vnet_id         = module.network_uk.vnet_id
  endpoint_subnet_id      = module.network_uk.endpoint_subnet_id
  tags                    = var.tags
  depends_on              = [module.sql_uk, module.dns_zone_sql]
}

module "aks_uk" {
  source                         = "../modules/aks"
  k8s_name                       = "az-uks-aks-${var.suffix}"
  k8s_dns_prefix                 = "az-uks-aks-${var.suffix}"
  k8s_resource_group_name        = "az-uks-rg-aks-${var.suffix}"
  k8s_enable_auto_scaling        = true
  k8s_version                    = var.uk_k8s_version
  k8_private_dns_zone_id         = module.dns_zone_aks_uk.zone_id
  k8s_node_subnet_id             = module.network_uk.aks_subnet_id
  k8s_admin                      = var.k8s_admin
  k8s_key                        = var.k8s_key
  k8s_kubelet_uai_client_id      = azurerm_user_assigned_identity.uaidentity.client_id
  k8s_kubelet_uai_principal_id   = azurerm_user_assigned_identity.uaidentity.principal_id
  k8s_kubelet_uai_id             = azurerm_user_assigned_identity.uaidentity.id
  k8s_uai_id                     = azurerm_user_assigned_identity.uaidentity.id
  k8s_log_analytics_workspace_id = azurerm_log_analytics_workspace.laworkspace.id
  k8s_monitor_workspace_id       = azurerm_monitor_workspace.amworkspace.id
  resource_group_location        = azurerm_resource_group.rguk.location
  resource_group_name            = azurerm_resource_group.rguk.name
  azuread_tenant_id              = data.azurerm_client_config.current.tenant_id
  azuread_admin_group_ids        = [var.dbadmin_azuread_object_id]
  tags                           = var.tags
  depends_on                     = [azurerm_user_assigned_identity.uaidentity, module.dns_zone_aks_uk]
}
#endregion

#region UK West (Backup) Resources
module "storage_uk_dr_flow_logs" {
  source               = "../modules/storage-account"
  storage_account_name = "acnyscazukwvnetlogs${local.short_suffix}"
  access_tier          = "Cool"
  location             = azurerm_resource_group.rgukdr.location
  resource_group_name  = azurerm_resource_group.rgukdr.name
  delete_after_days    = 90
  tags                 = var.tags
}

resource "azurerm_public_ip" "pip_nat_uk_dr" {
  name                = "az-ukw-pip-nat-${var.suffix}"
  domain_name_label   = "az-ukw-pip-nat-${var.suffix}"
  reverse_fqdn        = "az-ukw-pip-nat-${var.suffix}.${azurerm_resource_group.rgukdr.location}.cloudapp.azure.com."
  resource_group_name = azurerm_resource_group.rgukdr.name
  location            = azurerm_resource_group.rgukdr.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = []
  tags                = var.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["ResourceCreatedOn"]]
  }
}

module "network_uk_dr" {
  source                   = "../modules/network"
  location                 = azurerm_resource_group.rgukdr.location
  resource_group_name      = azurerm_resource_group.rgukdr.name
  network_watcher_name     = "NetworkWatcher_ukwest"
  network_watcher_rg_name  = "NetworkWatcherRG"
  vnet_name                = "az-ukw-vnet"
  suffix                   = var.suffix
  vnet_address_space       = var.uk_dr_vnet_address_space
  vpc_flow_logs_storage_id = module.storage_uk_dr_flow_logs.storage_account_id
  nat_gateway_public_ip_id = azurerm_public_ip.pip_nat_uk_dr.id
  enable_egress_smtp       = true
  whitelist_regions        = local.regions
  tags                     = var.tags
}

module "sql_uk_dr" {
  source                          = "../modules/sql"
  location                        = azurerm_resource_group.rgukdr.location
  resource_group_name             = azurerm_resource_group.rgukdr.name
  sql_srv_name                    = "acn-ysc-az-ukw-sql01-${local.short_suffix}"
  administrator_login             = var.dbadmin
  administrator_login_password    = var.dbadmin_password
  administrator_azuread_username  = var.dbadmin_azuread_username
  administrator_azuread_object_id = var.dbadmin_azuread_object_id
  create_catalog                  = true
  source_base_tenant_db_id        = module.sql_uk.base_tenant_db_id
  source_catalog_db_id            = module.sql_uk.catalog_db_id
  pool_sku                        = 200
  pool_db_max_capacity            = 100
  log_analytics_workspace_id      = azurerm_log_analytics_workspace.laworkspace.id
  whitelist_ips                   = var.acn_vms
  tags                            = var.tags
}

module "endpoint_uk_dr" {
  source                  = "../modules/endpoint"
  srv_id                  = module.sql_uk_dr.sql_server_id
  srv_name                = module.sql_uk_dr.sql_server_name
  location                = azurerm_resource_group.rgukdr.location
  resource_group_name     = azurerm_resource_group.rgukdr.name
  dns_resource_group_name = azurerm_resource_group.rguk.name
  dns_zone_name           = module.dns_zone_sql.zone_name
  subresource_names       = ["sqlServer"]
  network_vnet_id         = module.network_uk_dr.vnet_id
  endpoint_subnet_id      = module.network_uk_dr.endpoint_subnet_id
  tags                    = var.tags
  depends_on              = [module.sql_uk_dr, module.dns_zone_sql]
}

module "aks_uk_dr" {
  source                                          = "../modules/aks"
  k8s_name                                        = "az-ukw-aks-${var.suffix}"
  k8s_dns_prefix                                  = "az-ukw-aks-${var.suffix}"
  k8s_resource_group_name                         = "az-ukw-rg-aks-${var.suffix}"
  k8s_enable_auto_scaling                         = true
  k8s_version                                     = var.uk_dr_k8s_version
  k8_private_dns_zone_id                          = module.dns_zone_aks_ukdr.zone_id
  k8s_node_subnet_id                              = module.network_uk_dr.aks_subnet_id
  k8s_admin                                       = var.k8s_admin
  k8s_key                                         = var.k8s_key
  k8s_kubelet_uai_client_id                       = azurerm_user_assigned_identity.uaidentity.client_id
  k8s_kubelet_uai_principal_id                    = azurerm_user_assigned_identity.uaidentity.principal_id
  k8s_kubelet_uai_id                              = azurerm_user_assigned_identity.uaidentity.id
  k8s_uai_id                                      = azurerm_user_assigned_identity.uaidentity.id
  k8s_log_analytics_workspace_id                  = azurerm_log_analytics_workspace.laworkspace.id
  k8s_log_analytics_workspace_location            = azurerm_log_analytics_workspace.laworkspace.location
  k8s_log_analytics_workspace_resource_group_name = azurerm_log_analytics_workspace.laworkspace.resource_group_name
  k8s_monitor_workspace_id                        = azurerm_monitor_workspace.amworkspace.id
  resource_group_location                         = azurerm_resource_group.rgukdr.location
  resource_group_name                             = azurerm_resource_group.rgukdr.name
  azuread_tenant_id                               = data.azurerm_client_config.current.tenant_id
  azuread_admin_group_ids                         = [var.dbadmin_azuread_object_id]
  tags                                            = var.tags
  depends_on                                      = [azurerm_user_assigned_identity.uaidentity, module.dns_zone_aks_ukdr]
}
#endregion

#region EU West (Main) Resources
module "storage_eu_flow_logs" {
  source               = "../modules/storage-account"
  storage_account_name = "acnyscazeuwvnetlogs${local.short_suffix}"
  access_tier          = "Cool"
  location             = azurerm_resource_group.rgeu.location
  resource_group_name  = azurerm_resource_group.rgeu.name
  delete_after_days    = 90
  tags                 = var.tags
}

module "network_eu" {
  source                   = "../modules/network"
  location                 = azurerm_resource_group.rgeu.location
  resource_group_name      = azurerm_resource_group.rgeu.name
  network_watcher_name     = "NetworkWatcher_westeurope"
  network_watcher_rg_name  = "NetworkWatcherRG"
  vnet_name                = "az-euw-vnet"
  suffix                   = var.suffix
  vnet_address_space       = var.eu_vnet_address_space
  vpc_flow_logs_storage_id = module.storage_eu_flow_logs.storage_account_id
  nat_gateway_public_ip_id = null
  whitelist_regions        = local.regions
  tags                     = var.tags
}

module "sql_eu" {
  source                          = "../modules/sql"
  location                        = azurerm_resource_group.rgeu.location
  resource_group_name             = azurerm_resource_group.rgeu.name
  sql_srv_name                    = "acn-ysc-az-euw-sql01-${local.short_suffix}"
  administrator_login             = var.dbadmin
  administrator_login_password    = var.dbadmin_password
  administrator_azuread_username  = var.dbadmin_azuread_username
  administrator_azuread_object_id = var.dbadmin_azuread_object_id
  create_catalog                  = false
  source_base_tenant_db_id        = null
  source_catalog_db_id            = null
  failover_name                   = "acn-ysc-az-eu-sql01-${local.short_suffix}"
  failover_partner_id             = module.sql_eu_dr.sql_server_id
  pool_sku                        = 50
  pool_db_max_capacity            = 20
  log_analytics_workspace_id      = azurerm_log_analytics_workspace.laworkspace.id
  whitelist_ips                   = var.acn_vms
  tags                            = var.tags
}

module "endpoint_eu" {
  source                  = "../modules/endpoint"
  srv_id                  = module.sql_eu.sql_server_id
  srv_name                = module.sql_eu.sql_server_name
  location                = azurerm_resource_group.rgeu.location
  resource_group_name     = azurerm_resource_group.rgeu.name
  dns_resource_group_name = azurerm_resource_group.rguk.name
  dns_zone_name           = module.dns_zone_sql.zone_name
  subresource_names       = ["sqlServer"]
  network_vnet_id         = module.network_eu.vnet_id
  endpoint_subnet_id      = module.network_eu.endpoint_subnet_id
  tags                    = var.tags
  depends_on              = [module.sql_eu, module.dns_zone_sql]
}
#endregion

#region EU North (Backup) Resources
module "storage_eu_dr_flow_logs" {
  source               = "../modules/storage-account"
  storage_account_name = "acnyscazeunvnetlogs${local.short_suffix}"
  access_tier          = "Cool"
  location             = azurerm_resource_group.rgeudr.location
  resource_group_name  = azurerm_resource_group.rgeudr.name
  delete_after_days    = 90
  tags                 = var.tags
}

module "network_eu_dr" {
  source                   = "../modules/network"
  location                 = azurerm_resource_group.rgeudr.location
  resource_group_name      = azurerm_resource_group.rgeudr.name
  network_watcher_name     = "NetworkWatcher_northeurope"
  network_watcher_rg_name  = "NetworkWatcherRG"
  vnet_name                = "az-eun-vnet"
  suffix                   = var.suffix
  vnet_address_space       = var.eu_dr_vnet_address_space
  vpc_flow_logs_storage_id = module.storage_eu_dr_flow_logs.storage_account_id
  nat_gateway_public_ip_id = null
  whitelist_regions        = local.regions
  tags                     = var.tags
}

module "sql_eu_dr" {
  source                          = "../modules/sql"
  location                        = azurerm_resource_group.rgeudr.location
  resource_group_name             = azurerm_resource_group.rgeudr.name
  sql_srv_name                    = "acn-ysc-az-eun-sql01-${local.short_suffix}"
  administrator_login             = var.dbadmin
  administrator_login_password    = var.dbadmin_password
  administrator_azuread_username  = var.dbadmin_azuread_username
  administrator_azuread_object_id = var.dbadmin_azuread_object_id
  create_catalog                  = false
  source_base_tenant_db_id        = module.sql_eu.base_tenant_db_id
  source_catalog_db_id            = null
  pool_sku                        = 50
  pool_db_max_capacity            = 20
  log_analytics_workspace_id      = azurerm_log_analytics_workspace.laworkspace.id
  whitelist_ips                   = var.acn_vms
  tags                            = var.tags
}

module "endpoint_eu_dr" {
  source                  = "../modules/endpoint"
  srv_id                  = module.sql_eu_dr.sql_server_id
  srv_name                = module.sql_eu_dr.sql_server_name
  location                = azurerm_resource_group.rgeudr.location
  resource_group_name     = azurerm_resource_group.rgeudr.name
  dns_resource_group_name = azurerm_resource_group.rguk.name
  dns_zone_name           = module.dns_zone_sql.zone_name
  subresource_names       = ["sqlServer"]
  network_vnet_id         = module.network_eu_dr.vnet_id
  endpoint_subnet_id      = module.network_eu_dr.endpoint_subnet_id
  tags                    = var.tags
  depends_on              = [module.sql_eu_dr, module.dns_zone_sql]
}
#endregion

#region US East 2 (Main) Resources
module "storage_us_flow_logs" {
  source               = "../modules/storage-account"
  storage_account_name = "acnyscazusevnetlogs${local.short_suffix}"
  access_tier          = "Cool"
  location             = azurerm_resource_group.rgus.location
  resource_group_name  = azurerm_resource_group.rgus.name
  delete_after_days    = 90
  tags                 = var.tags
}

module "network_us" {
  source                   = "../modules/network"
  location                 = azurerm_resource_group.rgus.location
  resource_group_name      = azurerm_resource_group.rgus.name
  network_watcher_name     = "NetworkWatcher_eastus2"
  network_watcher_rg_name  = "NetworkWatcherRG"
  vnet_name                = "az-use-vnet"
  suffix                   = var.suffix
  vnet_address_space       = var.us_vnet_address_space
  vpc_flow_logs_storage_id = module.storage_us_flow_logs.storage_account_id
  nat_gateway_public_ip_id = null
  whitelist_regions        = local.regions
  tags                     = var.tags
}

module "sql_us" {
  source                          = "../modules/sql"
  location                        = azurerm_resource_group.rgus.location
  resource_group_name             = azurerm_resource_group.rgus.name
  sql_srv_name                    = "acn-ysc-az-use-sql01-${local.short_suffix}"
  administrator_login             = var.dbadmin
  administrator_login_password    = var.dbadmin_password
  administrator_azuread_username  = var.dbadmin_azuread_username
  administrator_azuread_object_id = var.dbadmin_azuread_object_id
  create_catalog                  = false
  source_base_tenant_db_id        = null
  source_catalog_db_id            = null
  failover_name                   = "acn-ysc-az-us-sql01-${local.short_suffix}"
  failover_partner_id             = module.sql_us_dr.sql_server_id
  pool_sku                        = 100
  pool_db_max_capacity            = 50
  log_analytics_workspace_id      = azurerm_log_analytics_workspace.laworkspace.id
  whitelist_ips                   = var.acn_vms
  tags                            = var.tags
}

module "endpoint_us" {
  source                  = "../modules/endpoint"
  srv_id                  = module.sql_us.sql_server_id
  srv_name                = module.sql_us.sql_server_name
  location                = azurerm_resource_group.rgus.location
  resource_group_name     = azurerm_resource_group.rgus.name
  dns_resource_group_name = azurerm_resource_group.rguk.name
  dns_zone_name           = module.dns_zone_sql.zone_name
  subresource_names       = ["sqlServer"]
  network_vnet_id         = module.network_us.vnet_id
  endpoint_subnet_id      = module.network_us.endpoint_subnet_id
  tags                    = var.tags
  depends_on              = [module.sql_us, module.dns_zone_sql]
}
#endregion

#region US Central (Backup) Resources
module "storage_us_dr_flow_logs" {
  source               = "../modules/storage-account"
  storage_account_name = "acnyscazuscvnetlogs${local.short_suffix}"
  access_tier          = "Cool"
  location             = azurerm_resource_group.rgusdr.location
  resource_group_name  = azurerm_resource_group.rgusdr.name
  delete_after_days    = 90
  tags                 = var.tags
}

module "network_us_dr" {
  source                   = "../modules/network"
  location                 = azurerm_resource_group.rgusdr.location
  resource_group_name      = azurerm_resource_group.rgusdr.name
  network_watcher_name     = "NetworkWatcher_centralus"
  network_watcher_rg_name  = "NetworkWatcherRG"
  vnet_name                = "az-usc-vnet"
  suffix                   = var.suffix
  vnet_address_space       = var.us_dr_vnet_address_space
  vpc_flow_logs_storage_id = module.storage_us_dr_flow_logs.storage_account_id
  nat_gateway_public_ip_id = null
  whitelist_regions        = local.regions
  tags                     = var.tags
}

module "sql_us_dr" {
  source                          = "../modules/sql"
  location                        = azurerm_resource_group.rgusdr.location
  resource_group_name             = azurerm_resource_group.rgusdr.name
  sql_srv_name                    = "acn-ysc-az-usc-sql01-${local.short_suffix}"
  administrator_login             = var.dbadmin
  administrator_login_password    = var.dbadmin_password
  administrator_azuread_username  = var.dbadmin_azuread_username
  administrator_azuread_object_id = var.dbadmin_azuread_object_id
  create_catalog                  = false
  source_base_tenant_db_id        = module.sql_us.base_tenant_db_id
  source_catalog_db_id            = null
  pool_sku                        = 100
  pool_db_max_capacity            = 50
  log_analytics_workspace_id      = azurerm_log_analytics_workspace.laworkspace.id
  whitelist_ips                   = var.acn_vms
  tags                            = var.tags
}

module "endpoint_us_dr" {
  source                  = "../modules/endpoint"
  srv_id                  = module.sql_us_dr.sql_server_id
  srv_name                = module.sql_us_dr.sql_server_name
  location                = azurerm_resource_group.rgusdr.location
  resource_group_name     = azurerm_resource_group.rgusdr.name
  dns_resource_group_name = azurerm_resource_group.rguk.name
  dns_zone_name           = module.dns_zone_sql.zone_name
  subresource_names       = ["sqlServer"]
  network_vnet_id         = module.network_us_dr.vnet_id
  endpoint_subnet_id      = module.network_us_dr.endpoint_subnet_id
  tags                    = var.tags
  depends_on              = [module.sql_us_dr, module.dns_zone_sql]
}
#endregion

#region AU East (Main) Resources
module "storage_au_flow_logs" {
  source               = "../modules/storage-account"
  storage_account_name = "acnyscazauevnetlogs${local.short_suffix}"
  access_tier          = "Cool"
  location             = azurerm_resource_group.rgau.location
  resource_group_name  = azurerm_resource_group.rgau.name
  delete_after_days    = 90
  tags                 = var.tags
}

module "network_au" {
  source                   = "../modules/network"
  location                 = azurerm_resource_group.rgau.location
  resource_group_name      = azurerm_resource_group.rgau.name
  network_watcher_name     = "NetworkWatcher_australiaeast"
  network_watcher_rg_name  = "NetworkWatcherRG"
  vnet_name                = "az-aue-vnet"
  suffix                   = var.suffix
  vnet_address_space       = var.au_vnet_address_space
  vpc_flow_logs_storage_id = module.storage_au_flow_logs.storage_account_id
  nat_gateway_public_ip_id = null
  whitelist_regions        = local.regions
  tags                     = var.tags
}

module "sql_au" {
  source                          = "../modules/sql"
  location                        = azurerm_resource_group.rgau.location
  resource_group_name             = azurerm_resource_group.rgau.name
  sql_srv_name                    = "acn-ysc-az-aue-sql01-${local.short_suffix}"
  administrator_login             = var.dbadmin
  administrator_login_password    = var.dbadmin_password
  administrator_azuread_username  = var.dbadmin_azuread_username
  administrator_azuread_object_id = var.dbadmin_azuread_object_id
  create_catalog                  = false
  source_base_tenant_db_id        = null
  source_catalog_db_id            = null
  failover_name                   = "acn-ysc-az-au-sql01-${local.short_suffix}"
  failover_partner_id             = module.sql_au_dr.sql_server_id
  pool_sku                        = 50
  pool_db_max_capacity            = 20
  log_analytics_workspace_id      = azurerm_log_analytics_workspace.laworkspace.id
  whitelist_ips                   = var.acn_vms
  tags                            = var.tags
}

module "endpoint_au" {
  source                  = "../modules/endpoint"
  srv_id                  = module.sql_au.sql_server_id
  srv_name                = module.sql_au.sql_server_name
  location                = azurerm_resource_group.rgau.location
  resource_group_name     = azurerm_resource_group.rgau.name
  dns_resource_group_name = azurerm_resource_group.rguk.name
  dns_zone_name           = module.dns_zone_sql.zone_name
  subresource_names       = ["sqlServer"]
  network_vnet_id         = module.network_au.vnet_id
  endpoint_subnet_id      = module.network_au.endpoint_subnet_id
  tags                    = var.tags
  depends_on              = [module.sql_au, module.dns_zone_sql]
}
#endregion

#region AU Southeast (Backup) Resources
module "storage_au_dr_flow_logs" {
  source               = "../modules/storage-account"
  storage_account_name = "acnyscazausvnetlogs${local.short_suffix}"
  access_tier          = "Cool"
  location             = azurerm_resource_group.rgaudr.location
  resource_group_name  = azurerm_resource_group.rgaudr.name
  delete_after_days    = 90
  tags                 = var.tags
}

module "network_au_dr" {
  source                   = "../modules/network"
  location                 = azurerm_resource_group.rgaudr.location
  resource_group_name      = azurerm_resource_group.rgaudr.name
  network_watcher_name     = "NetworkWatcher_australiasoutheast"
  network_watcher_rg_name  = "NetworkWatcherRG"
  vnet_name                = "az-aus-vnet"
  suffix                   = var.suffix
  vnet_address_space       = var.au_dr_vnet_address_space
  vpc_flow_logs_storage_id = module.storage_au_dr_flow_logs.storage_account_id
  nat_gateway_public_ip_id = null
  whitelist_regions        = local.regions
  tags                     = var.tags
}

module "sql_au_dr" {
  source                          = "../modules/sql"
  location                        = azurerm_resource_group.rgaudr.location
  resource_group_name             = azurerm_resource_group.rgaudr.name
  sql_srv_name                    = "acn-ysc-az-aus-sql01-${local.short_suffix}"
  administrator_login             = var.dbadmin
  administrator_login_password    = var.dbadmin_password
  administrator_azuread_username  = var.dbadmin_azuread_username
  administrator_azuread_object_id = var.dbadmin_azuread_object_id
  create_catalog                  = false
  source_base_tenant_db_id        = module.sql_au.base_tenant_db_id
  source_catalog_db_id            = null
  pool_sku                        = 50
  pool_db_max_capacity            = 20
  log_analytics_workspace_id      = azurerm_log_analytics_workspace.laworkspace.id
  whitelist_ips                   = var.acn_vms
  tags                            = var.tags
}

module "endpoint_au_dr" {
  source                  = "../modules/endpoint"
  srv_id                  = module.sql_au_dr.sql_server_id
  srv_name                = module.sql_au_dr.sql_server_name
  location                = azurerm_resource_group.rgaudr.location
  resource_group_name     = azurerm_resource_group.rgaudr.name
  dns_resource_group_name = azurerm_resource_group.rguk.name
  dns_zone_name           = module.dns_zone_sql.zone_name
  subresource_names       = ["sqlServer"]
  network_vnet_id         = module.network_au_dr.vnet_id
  endpoint_subnet_id      = module.network_au_dr.endpoint_subnet_id
  tags                    = var.tags
  depends_on              = [module.sql_au_dr, module.dns_zone_sql]
}
#endregion
