terraform {
  backend "azurerm" {
  }
}

resource "azurerm_resource_group" "rgbackend" {
  name     = "az-uks-rg-tfstate-${var.suffix}"
  location = "UK South"
  tags     = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

module "storage_backend" {
  source               = "../modules/storage-account"
  storage_account_name = "acnyscazukstfstate${local.short_suffix}"
  access_tier          = "Cool"
  versioning           = true
  location             = azurerm_resource_group.rgbackend.location
  resource_group_name  = azurerm_resource_group.rgbackend.name
  tags                 = var.tags
}

resource "azurerm_storage_container" "storage_tfstate_container" {
  name                  = "tfstate"
  container_access_type = "private"
  storage_account_id    = module.storage_backend.storage_account_id
}

resource "azurerm_storage_container" "storage_backup_container" {
  name                  = "velerobackups"
  container_access_type = "private"
  storage_account_id    = module.storage_backend.storage_account_id
}

resource "azurerm_storage_container" "repo_backup_container" {
  name                  = "repositorybackups"
  container_access_type = "private"
  storage_account_id    = module.storage_backend.storage_account_id
}
