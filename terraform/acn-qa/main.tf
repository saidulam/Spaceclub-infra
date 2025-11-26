#region External Resources
data "azurerm_client_config" "current" {}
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
resource "azurerm_log_analytics_workspace" "laworkspace" {
  name                            = "az-uks-la-${var.suffix}"
  location                        = azurerm_resource_group.rguk.location
  resource_group_name             = azurerm_resource_group.rguk.name
  sku                             = "PerGB2018"
  allow_resource_only_permissions = true
  retention_in_days               = 31
  tags                            = var.tags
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
  retention_in_days   = 90
  sampling_percentage = 100
  tags                = merge({ "hidden-link:Insights.Sourcemap.Storage" = jsonencode({ Uri = var.source_maps_uri }) }, var.tags)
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
      allowed_origins    = ["https://yscqq.b2clogin.com", "https://qa-yscq.dev.Spaceclub.com", "https://login.microsoftonline.com"]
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

module "alerts" {
  source                  = "../modules/alerts"
  env                     = var.env
  resource_group_location = azurerm_resource_group.rguk.location
  resource_group_name     = azurerm_resource_group.rguk.name
  app_insights_id         = azurerm_application_insights.appinsights.id
  tags                    = var.tags
}
#endregion

#region UK South (Main) Resources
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
  pool_sku                        = 100
  pool_db_max_capacity            = 50
  log_analytics_workspace_id      = azurerm_log_analytics_workspace.laworkspace.id
  whitelist_ips                   = var.acn_vms
  tags                            = var.tags
}
#endregion

#region Integration with INT environment
data "azurerm_virtual_network" "int_uk_vnet" {
  name                = var.int_uk_vnet_name
  resource_group_name = var.int_uk_rg_name
}

data "azurerm_subnet" "int_uk_endpoint_subnet" {
  name                 = "sub-endpoint"
  virtual_network_name = var.int_uk_vnet_name
  resource_group_name  = var.int_uk_rg_name
}

module "endpoint_uk" {
  source                  = "../modules/endpoint"
  srv_id                  = module.sql_uk.sql_server_id
  srv_name                = module.sql_uk.sql_server_name
  location                = azurerm_resource_group.rguk.location
  resource_group_name     = azurerm_resource_group.rguk.name
  dns_resource_group_name = var.int_uk_rg_name # resources from INT environment
  dns_zone_name           = "privatelink.database.windows.net"
  subresource_names       = ["sqlServer"]
  network_vnet_id         = data.azurerm_virtual_network.int_uk_vnet.id   # resources from INT environment
  endpoint_subnet_id      = data.azurerm_subnet.int_uk_endpoint_subnet.id # resources from INT environment
  tags                    = var.tags
  depends_on              = [module.sql_uk]
}

module "endpoint_vault" {
  source                  = "../modules/endpoint"
  srv_id                  = module.key_vault.key_vault_id
  srv_name                = module.key_vault.key_vault_name
  location                = azurerm_resource_group.rguk.location
  resource_group_name     = azurerm_resource_group.rguk.name
  dns_resource_group_name = var.int_uk_rg_name # resources from INT environment
  dns_zone_name           = "privatelink.vaultcore.azure.net"
  subresource_names       = ["vault"]
  network_vnet_id         = data.azurerm_virtual_network.int_uk_vnet.id   # resources from INT environment
  endpoint_subnet_id      = data.azurerm_subnet.int_uk_endpoint_subnet.id # resources from INT environment
  tags                    = var.tags
  depends_on              = [module.key_vault]
}
#endregion
