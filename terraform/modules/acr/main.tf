resource "azurerm_container_registry" "acr" {
  name                          = var.cr_name
  resource_group_name           = var.resource_group_name
  location                      = var.resource_group_location
  sku                           = "Premium"
  admin_enabled                 = false
  zone_redundancy_enabled       = false
  public_network_access_enabled = true
  data_endpoint_enabled         = true
  dynamic "georeplications" {
    for_each = var.geo_regions
    content {
      location                  = georeplications.value
      zone_redundancy_enabled   = false
      regional_endpoint_enabled = true
      tags                      = var.tags
    }
  }
  tags = var.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["ResourceCreatedOn"], georeplications[0].tags["ResourceCreatedOn"], georeplications[1].tags["ResourceCreatedOn"], georeplications[2].tags["ResourceCreatedOn"], georeplications[3].tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_container_registry_task" "acr_purge" {
  name                  = "weekly-purge-task"
  container_registry_id = azurerm_container_registry.acr.id
  platform {
    os = "Linux"
  }
  agent_setting {
    cpu = 2
  }
  encoded_step {
    task_content = base64encode(yamlencode(
      {
        version : "v1.1.0",
        steps : [
          {
            cmd : "mcr.microsoft.com/acr/acr-cli:0.5 purge --ago 90d --keep 21 --untagged --filter '^yscq-.*$:.*' ",
            disableWorkingDirectoryOverride : true,
            timeout : 3600
          }
        ]
      }
    ))
  }
  timer_trigger {
    name     = "Weekly"
    schedule = "0 1 * * Sun"
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}