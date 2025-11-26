data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "keyvlt" {
  name                          = var.key_vault_name
  location                      = var.location
  resource_group_name           = var.resource_group_name
  tenant_id                     = data.azurerm_client_config.current.tenant_id
  enabled_for_disk_encryption   = true
  purge_protection_enabled      = true
  public_network_access_enabled = true
  sku_name                      = "standard"
  network_acls {
    default_action = "Allow"
    bypass         = "AzureServices"
  }
  tags = var.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_monitor_diagnostic_setting" "kv_logs" {
  name                       = "${var.key_vault_name}-logs"
  target_resource_id         = azurerm_key_vault.keyvlt.id
  log_analytics_workspace_id = var.log_analytics_workspace_id
  enabled_log {
    category_group = "allLogs"
  }
  enabled_log {
    category_group = "audit"
  }
  metric {
    category = "AllMetrics"
  }
}
