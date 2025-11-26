resource "azurerm_data_factory" "adf" {
  name                            = "acn-ysc-az-uks-adf-${local.short_suffix}"
  resource_group_name             = azurerm_resource_group.rguk.name
  location                        = azurerm_resource_group.rguk.location
  public_network_enabled          = false
  managed_virtual_network_enabled = true
  identity {
    type         = "UserAssigned"
    identity_ids = [data.azurerm_user_assigned_identity.uaidentity.id]
  }
  vsts_configuration {
    tenant_id          = var.df_tenant_id
    account_name       = "YSCConsulting"
    project_name       = "DataWarehouse"
    repository_name    = "DataFactory"
    branch_name        = "main"
    root_folder        = "/adf-resources"
    publishing_enabled = true
  }
  tags = var.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_monitor_diagnostic_setting" "adf_logs" {
  name                           = "${azurerm_data_factory.adf.name}-logs"
  target_resource_id             = azurerm_data_factory.adf.id
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.laworkspace.id
  log_analytics_destination_type = "Dedicated"
  enabled_log {
    category = "ActivityRuns"
  }
  enabled_log {
    category = "PipelineRuns"
  }
  enabled_log {
    category = "TriggerRuns"
  }
  metric {
    category = "AllMetrics"
  }
}

resource "azurerm_data_factory_integration_runtime_azure" "adf-runtime" {
  name                    = "UKSouthIntegrationRuntimeWithVNet"
  data_factory_id         = azurerm_data_factory.adf.id
  location                = "UK South"
  compute_type            = "General"
  cleanup_enabled         = true
  virtual_network_enabled = true
  core_count              = 8
  time_to_live_min        = 0
}

resource "azurerm_data_factory_credential_user_managed_identity" "adf-identity" {
  name            = "user-assigned-mi"
  data_factory_id = azurerm_data_factory.adf.id
  identity_id     = data.azurerm_user_assigned_identity.uaidentity.id
}

module "storage_snowflake_stage" {
  source               = "../modules/storage-account"
  storage_account_name = "acnyscazuksadfstage${local.short_suffix}"
  access_tier          = "Hot"
  location             = azurerm_resource_group.rguk.location
  resource_group_name  = azurerm_resource_group.rguk.name
  tags                 = var.tags
}

resource "azurerm_storage_container" "storage_snowflake_container" {
  name                  = "staging"
  container_access_type = "private"
  storage_account_id    = module.storage_snowflake_stage.storage_account_id
}

# resource "time_rotating" "yearly" {
#   rotation_years = 1
# }

# data "azurerm_storage_account_sas" "storage_sas" {
#   connection_string = module.storage_snowflake_stage.storage_account_primary_connection_string
#   https_only        = true
#   start             = formatdate("YYYY-MM-DD", time_rotating.yearly.rfc3339)
#   expiry            = formatdate("YYYY-MM-DD", timeadd(time_rotating.yearly.rotation_rfc3339, "4320h")) # 180 days
#   services {
#     blob  = true
#     queue = false
#     table = false
#     file  = false
#   }
#   resource_types {
#     service   = true
#     container = true
#     object    = true
#   }
#   permissions {
#     read    = true
#     add     = true
#     create  = true
#     write   = true
#     delete  = true
#     list    = true
#     update  = false
#     process = false
#     tag     = false
#     filter  = false
#   }
# }

resource "azurerm_data_factory_managed_private_endpoint" "adf-keyvault-endpoint" {
  name               = "vault-endpoint"
  data_factory_id    = azurerm_data_factory.adf.id
  target_resource_id = module.key_vault.key_vault_id
  subresource_name   = "vault"
}

resource "azurerm_data_factory_managed_private_endpoint" "adf-sqluk-endpoint" {
  name               = "sql-uk-endpoint"
  data_factory_id    = azurerm_data_factory.adf.id
  target_resource_id = module.sql_uk.sql_server_id
  subresource_name   = "sqlServer"
}

resource "azurerm_data_factory_managed_private_endpoint" "adf-sqlukdr-endpoint" {
  name               = "sql-ukdr-endpoint"
  data_factory_id    = azurerm_data_factory.adf.id
  target_resource_id = module.sql_uk_dr.sql_server_id
  subresource_name   = "sqlServer"
}

resource "azurerm_data_factory_managed_private_endpoint" "adf-sqleu-endpoint" {
  name               = "sql-eu-endpoint"
  data_factory_id    = azurerm_data_factory.adf.id
  target_resource_id = module.sql_eu.sql_server_id
  subresource_name   = "sqlServer"
}

resource "azurerm_data_factory_managed_private_endpoint" "adf-sqleudr-endpoint" {
  name               = "sql-eudr-endpoint"
  data_factory_id    = azurerm_data_factory.adf.id
  target_resource_id = module.sql_eu_dr.sql_server_id
  subresource_name   = "sqlServer"
}

resource "azurerm_data_factory_managed_private_endpoint" "adf-sqlus-endpoint" {
  name               = "sql-us-endpoint"
  data_factory_id    = azurerm_data_factory.adf.id
  target_resource_id = module.sql_us.sql_server_id
  subresource_name   = "sqlServer"
}

resource "azurerm_data_factory_managed_private_endpoint" "adf-sqlusdr-endpoint" {
  name               = "sql-usdr-endpoint"
  data_factory_id    = azurerm_data_factory.adf.id
  target_resource_id = module.sql_us_dr.sql_server_id
  subresource_name   = "sqlServer"
}

resource "azurerm_data_factory_managed_private_endpoint" "adf-sqlau-endpoint" {
  name               = "sql-au-endpoint"
  data_factory_id    = azurerm_data_factory.adf.id
  target_resource_id = module.sql_au.sql_server_id
  subresource_name   = "sqlServer"
}

resource "azurerm_data_factory_managed_private_endpoint" "adf-sqlaudr-endpoint" {
  name               = "sql-audr-endpoint"
  data_factory_id    = azurerm_data_factory.adf.id
  target_resource_id = module.sql_au_dr.sql_server_id
  subresource_name   = "sqlServer"
}

resource "azurerm_data_factory_managed_private_endpoint" "adf-blob-storage-endpoint" {
  name               = "storage-staging-endpoint"
  data_factory_id    = azurerm_data_factory.adf.id
  target_resource_id = module.storage_snowflake_stage.storage_account_id
  subresource_name   = "blob"
}

resource "azurerm_data_factory_linked_custom_service" "adf-keyvault-link" {
  name            = "vault-link"
  data_factory_id = azurerm_data_factory.adf.id
  type            = "AzureKeyVault"
  integration_runtime {
    name = azurerm_data_factory_integration_runtime_azure.adf-runtime.name
  }
  type_properties_json = jsonencode({
    baseUrl            = "${module.key_vault.key_vault_uri}"
    authenticationType = "ManagedServiceIdentity"
    credential = {
      type          = "CredentialReference"
      referenceName = "user-assigned-mi"
    }
  })
}

resource "azurerm_data_factory_linked_service_sql_server" "adf-sql-link" {
  name                     = "sql-link"
  data_factory_id          = azurerm_data_factory.adf.id
  integration_runtime_name = azurerm_data_factory_integration_runtime_azure.adf-runtime.name
  connection_string        = "Integrated Security=False;Data Source=@{linkedService().ServerName}.database.windows.net;Initial Catalog=@{linkedService().DatabaseName};User ID=${var.dbadmin};encrypt=True;trustservercertificate=False"
  key_vault_password {
    linked_service_name = "vault-link"
    secret_name         = "Database--Password"
  }
  parameters = {
    ServerName   = "acn-ysc-az-uk-sql01-${local.short_suffix}"
    DatabaseName = "base-tenant-db"
  }
}

resource "azurerm_data_factory_linked_custom_service" "adf-snowflake-v2-link" {
  name            = "snowflake-v2-link"
  data_factory_id = azurerm_data_factory.adf.id
  type            = "SnowflakeV2"
  integration_runtime {
    name = azurerm_data_factory_integration_runtime_azure.adf-runtime.name
  }
  type_properties_json = jsonencode({
    authenticationType = "KeyPair"
    accountIdentifier  = "${var.df_snowflake_account}"
    user               = "${var.df_snowflake_user}"
    database           = "${var.df_snowflake_database}"
    warehouse          = "${var.df_snowflake_warehouse}"
    role               = "${var.df_snowflake_role}"
    privateKey = {
      type = "AzureKeyVaultSecret"
      store = {
        type          = "LinkedServiceReference"
        referenceName = "vault-link"
      }
      secret_name = "Snowflake--Key"
    }
  })
}

resource "azurerm_data_factory_linked_custom_service" "adf-blob-storage-link" {
  name            = "storage-staging-link"
  data_factory_id = azurerm_data_factory.adf.id
  type            = "AzureBlobStorage"
  integration_runtime {
    name = azurerm_data_factory_integration_runtime_azure.adf-runtime.name
  }
  type_properties_json = jsonencode({
    serviceEndpoint = "${module.storage_snowflake_stage.storage_account_primary_blob_endpoint}"
    accountKind     = "StorageV2"
    credential = {
      type          = "CredentialReference"
      referenceName = "user-assigned-mi"
    }
  })
}

resource "azurerm_data_factory_linked_custom_service" "adf-appinsight-link" {
  name            = "app-insights-link"
  data_factory_id = azurerm_data_factory.adf.id
  type            = "RestService"
  integration_runtime {
    name = azurerm_data_factory_integration_runtime_azure.adf-runtime.name
  }
  type_properties_json = jsonencode({
    url                               = "https://api.applicationinsights.io/v1/apps/${azurerm_application_insights.appinsights.app_id}/"
    authenticationType                = "ManagedServiceIdentity"
    aadResourceId                     = "https://api.applicationinsights.io"
    enableServerCertificateValidation = true
    credential = {
      type          = "CredentialReference"
      referenceName = "user-assigned-mi"
    }
  })
}
