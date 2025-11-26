resource "azurerm_storage_account" "sa" {
  name                             = var.storage_account_name
  resource_group_name              = var.resource_group_name
  location                         = var.location
  access_tier                      = var.access_tier
  public_network_access_enabled    = var.public_network
  account_tier                     = "Standard"
  account_replication_type         = "RAGRS"
  account_kind                     = "StorageV2"
  shared_access_key_enabled        = var.shared_access_enabled
  https_traffic_only_enabled       = true
  allow_nested_items_to_be_public  = false
  cross_tenant_replication_enabled = false
  min_tls_version                  = "TLS1_2"
  blob_properties {
    versioning_enabled = var.versioning
    delete_retention_policy {
      days = 30
    }
    container_delete_retention_policy {
      days = 30
    }
  }
  dynamic "static_website" {
    for_each = var.static_website ? { count = 1 } : {}
    content {
      index_document = "index.html"
    }
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_storage_management_policy" "storage_account_lifcycle" {
  count              = var.delete_after_days == null ? 0 : 1
  storage_account_id = azurerm_storage_account.sa.id
  rule {
    name    = "Delete_after_${var.delete_after_days}_days"
    enabled = true
    filters {
      blob_types = ["blockBlob"]
    }
    actions {
      base_blob {
        delete_after_days_since_modification_greater_than = var.delete_after_days
      }
      snapshot {
        delete_after_days_since_creation_greater_than = var.delete_after_days
      }
      version {
        delete_after_days_since_creation = var.delete_after_days
      }
    }
  }
}
