data "azurerm_client_config" "current" {}

resource "azurerm_mssql_server" "sqlsrv" {
  name                          = var.sql_srv_name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  version                       = "12.0"
  minimum_tls_version           = "1.2"
  public_network_access_enabled = length(var.whitelist_ips) > 0 ? true : false
  administrator_login           = var.administrator_login
  administrator_login_password  = var.administrator_login_password
  dynamic "azuread_administrator" {
    for_each = var.administrator_azuread_object_id != null && var.administrator_azuread_username != null ? [1] : []
    content {
      azuread_authentication_only = false
      tenant_id                   = data.azurerm_client_config.current.tenant_id
      login_username              = var.administrator_azuread_username
      object_id                   = var.administrator_azuread_object_id
    }
  }
  tags = var.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_mssql_firewall_rule" "whitelist" {
  for_each         = var.whitelist_ips
  name             = each.key
  server_id        = azurerm_mssql_server.sqlsrv.id
  start_ip_address = each.value
  end_ip_address   = each.value
}

resource "azurerm_mssql_server_extended_auditing_policy" "sqlsrvpolicy" {
  server_id                = azurerm_mssql_server.sqlsrv.id
  log_monitoring_enabled   = true
  retention_in_days        = 0
  audit_actions_and_groups = ["SUCCESSFUL_DATABASE_AUTHENTICATION_GROUP", "FAILED_DATABASE_AUTHENTICATION_GROUP"]
}

resource "azurerm_mssql_database_extended_auditing_policy" "masterpolicy" {
  database_id            = "${azurerm_mssql_server.sqlsrv.id}/databases/master"
  log_monitoring_enabled = true
  retention_in_days      = 0
}

resource "azurerm_monitor_diagnostic_setting" "sqllogs" {
  name                       = "${var.sql_srv_name}-logs"
  target_resource_id         = "${azurerm_mssql_server.sqlsrv.id}/databases/master"
  log_analytics_workspace_id = var.log_analytics_workspace_id
  enabled_log {
    category = "SQLSecurityAuditEvents"
  }
  metric {
    category = "Basic"
  }
  metric {
    category = "InstanceAndAppAdvanced"
  }
  metric {
    category = "WorkloadManagement"
  }
}

resource "azurerm_mssql_elasticpool" "sqlpool" {
  name                           = "${var.sql_srv_name}-pool"
  resource_group_name            = var.resource_group_name
  location                       = var.location
  server_name                    = azurerm_mssql_server.sqlsrv.name
  enclave_type                   = "Default"
  max_size_gb                    = var.pool_max_size_gb
  maintenance_configuration_name = local.maintenance_windows[var.location]
  sku {
    name     = "StandardPool"
    capacity = var.pool_sku
    tier     = "Standard"
  }
  per_database_settings {
    min_capacity = 0
    max_capacity = var.pool_db_max_capacity
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [name, tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_mssql_database" "basetenantdb" {
  name                                = "base-tenant-db"
  storage_account_type                = "Geo"
  enclave_type                        = "Default"
  create_mode                         = var.source_base_tenant_db_id != null ? "Secondary" : "Default"
  creation_source_database_id         = var.source_base_tenant_db_id
  server_id                           = azurerm_mssql_server.sqlsrv.id
  elastic_pool_id                     = azurerm_mssql_elasticpool.sqlpool.id
  transparent_data_encryption_enabled = true
  short_term_retention_policy {
    retention_days           = 35
    backup_interval_in_hours = 24
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_mssql_database" "dbcatalog" {
  count                               = var.create_catalog ? 1 : 0
  name                                = "catalog"
  storage_account_type                = "Geo"
  enclave_type                        = "Default"
  create_mode                         = var.source_catalog_db_id != null ? "Secondary" : "Default"
  creation_source_database_id         = var.source_catalog_db_id
  server_id                           = azurerm_mssql_server.sqlsrv.id
  elastic_pool_id                     = azurerm_mssql_elasticpool.sqlpool.id
  transparent_data_encryption_enabled = true
  short_term_retention_policy {
    retention_days           = 35
    backup_interval_in_hours = 24
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_mssql_failover_group" "fg" {
  count                                     = var.failover_partner_id != null ? 1 : 0
  name                                      = var.failover_name
  server_id                                 = azurerm_mssql_server.sqlsrv.id
  readonly_endpoint_failover_policy_enabled = true
  read_write_endpoint_failover_policy {
    mode = "Manual"
  }
  partner_server {
    id = var.failover_partner_id
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [databases, tags["ResourceCreatedOn"]]
  }
}
