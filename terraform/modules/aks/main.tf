resource "azurerm_kubernetes_cluster" "aks" {
  name                              = var.k8s_name
  location                          = var.resource_group_location
  resource_group_name               = var.resource_group_name
  dns_prefix_private_cluster        = var.k8s_dns_prefix
  node_resource_group               = var.k8s_resource_group_name
  kubernetes_version                = var.k8s_version
  private_dns_zone_id               = var.k8_private_dns_zone_id
  sku_tier                          = "Free"
  private_cluster_enabled           = true
  local_account_disabled            = true
  role_based_access_control_enabled = true
  workload_identity_enabled         = false
  node_os_upgrade_channel           = "NodeImage"
  image_cleaner_enabled             = true
  image_cleaner_interval_hours      = 336
  maintenance_window_node_os {
    frequency   = "Weekly"
    day_of_week = "Sunday"
    start_time  = "00:00"
    utc_offset  = "+00:00"
    interval    = 2
    duration    = 4
  }
  auto_scaler_profile {
    skip_nodes_with_local_storage = false
    skip_nodes_with_system_pods   = false
    scan_interval                 = "30s"
    new_pod_scale_up_delay        = "30s"
    scale_down_delay_after_add    = "30m"
  }
  azure_active_directory_role_based_access_control {
    azure_rbac_enabled     = true
    admin_group_object_ids = var.azuread_admin_group_ids
    tenant_id              = var.azuread_tenant_id
  }
  default_node_pool {
    name                         = "syspool"
    temporary_name_for_rotation  = "syspooltmp"
    auto_scaling_enabled         = var.k8s_enable_auto_scaling
    vnet_subnet_id               = var.k8s_node_subnet_id
    node_count                   = var.k8s_node_count_initial
    min_count                    = var.k8s_enable_auto_scaling ? var.k8s_node_count_min + 1 : null
    max_count                    = var.k8s_enable_auto_scaling ? var.k8s_node_count_max : null
    max_pods                     = var.k8s_node_max_pods
    vm_size                      = var.k8s_default_node_vm_size
    orchestrator_version         = var.k8s_version
    only_critical_addons_enabled = true
    node_public_ip_enabled       = false
    kubelet_disk_type            = "OS"
    scale_down_mode              = "Delete"
    type                         = "VirtualMachineScaleSets"
    os_sku                       = "Ubuntu"
    os_disk_type                 = "Ephemeral"
    os_disk_size_gb              = var.k8s_default_node_disk_size
    upgrade_settings {
      max_surge                = "1"
      drain_timeout_in_minutes = 30
    }
    tags = merge({ isto_containers = "Azure_AKS" }, var.tags)
  }
  identity {
    type         = "UserAssigned"
    identity_ids = [var.k8s_uai_id]
  }
  kubelet_identity {
    client_id                 = var.k8s_kubelet_uai_client_id
    object_id                 = var.k8s_kubelet_uai_principal_id
    user_assigned_identity_id = var.k8s_kubelet_uai_id
  }
  linux_profile {
    admin_username = var.k8s_admin
    ssh_key {
      key_data = var.k8s_key
    }
  }
  network_profile {
    network_plugin    = "azure"
    network_policy    = "azure"
    network_mode      = "transparent"
    service_cidr      = "172.19.0.0/16"
    dns_service_ip    = "172.19.0.10"
    load_balancer_sku = "standard"
    outbound_type     = "userAssignedNATGateway"
  }
  oms_agent {
    msi_auth_for_monitoring_enabled = true
    log_analytics_workspace_id      = var.k8s_log_analytics_workspace_id
  }
  monitor_metrics {
    annotations_allowed = null
    labels_allowed      = null
  }
  microsoft_defender {
    log_analytics_workspace_id = var.k8s_log_analytics_workspace_id
  }
  tags = merge({ isto_containers = "Azure_AKS" }, var.tags)
  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      default_node_pool[0].node_count,
      tags["ResourceCreatedOn"]
    ]
  }
}

resource "azurerm_kubernetes_cluster_node_pool" "user_pool" {
  name                   = "usrpool"
  kubernetes_cluster_id  = azurerm_kubernetes_cluster.aks.id
  auto_scaling_enabled   = var.k8s_enable_auto_scaling
  vnet_subnet_id         = var.k8s_node_subnet_id
  node_count             = var.k8s_node_count_initial
  min_count              = var.k8s_enable_auto_scaling ? var.k8s_node_count_min : null
  max_count              = var.k8s_enable_auto_scaling ? var.k8s_node_count_max : null
  max_pods               = var.k8s_node_max_pods
  vm_size                = var.k8s_worker_node_vm_size
  orchestrator_version   = var.k8s_version
  node_public_ip_enabled = false
  kubelet_disk_type      = "OS"
  mode                   = "User"
  scale_down_mode        = "Delete"
  os_type                = "Linux"
  os_sku                 = "Ubuntu"
  os_disk_type           = "Ephemeral"
  os_disk_size_gb        = var.k8s_default_node_disk_size
  upgrade_settings {
    max_surge                = "1"
    drain_timeout_in_minutes = 30
  }
  tags = merge({ isto_containers = "Azure_AKS" }, var.tags)
  lifecycle {
    ignore_changes = [
      node_count,
      tags["ResourceCreatedOn"]
    ]
  }
}

resource "azurerm_monitor_data_collection_rule" "aks" {
  name                = azurerm_kubernetes_cluster.aks.name
  resource_group_name = var.k8s_log_analytics_workspace_resource_group_name != null ? var.k8s_log_analytics_workspace_resource_group_name : var.resource_group_name
  location            = var.k8s_log_analytics_workspace_location != null ? var.k8s_log_analytics_workspace_location : var.resource_group_location
  kind                = "Linux"
  destinations {
    log_analytics {
      name                  = "ciworkspace"
      workspace_resource_id = var.k8s_log_analytics_workspace_id
    }
  }
  data_flow {
    streams      = ["Microsoft-ContainerInsights-Group-Default"]
    destinations = ["ciworkspace"]
  }
  data_sources {
    extension {
      name               = "ContainerInsightsExtension"
      extension_name     = "ContainerInsights"
      streams            = ["Microsoft-ContainerInsights-Group-Default"]
      input_data_sources = []
      extension_json = jsonencode({
        dataCollectionSettings = {
          interval               = "1m"
          namespaceFilteringMode = "Off"
          enableContainerLogV2   = true
        }
      })
    }
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_monitor_data_collection_rule_association" "aks" {
  name                    = azurerm_kubernetes_cluster.aks.name
  target_resource_id      = azurerm_kubernetes_cluster.aks.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.aks.id
}

resource "azurerm_monitor_data_collection_endpoint" "prom" {
  name                = "MSProm-${azurerm_kubernetes_cluster.aks.name}"
  resource_group_name = var.k8s_log_analytics_workspace_resource_group_name != null ? var.k8s_log_analytics_workspace_resource_group_name : var.resource_group_name
  location            = var.k8s_log_analytics_workspace_location != null ? var.k8s_log_analytics_workspace_location : var.resource_group_location
  kind                = "Linux"
  tags                = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_monitor_data_collection_rule" "prom" {
  name                        = "MSProm-${azurerm_kubernetes_cluster.aks.name}"
  resource_group_name         = var.k8s_log_analytics_workspace_resource_group_name != null ? var.k8s_log_analytics_workspace_resource_group_name : var.resource_group_name
  location                    = var.k8s_log_analytics_workspace_location != null ? var.k8s_log_analytics_workspace_location : var.resource_group_location
  data_collection_endpoint_id = azurerm_monitor_data_collection_endpoint.prom.id
  kind                        = "Linux"
  destinations {
    monitor_account {
      monitor_account_id = var.k8s_monitor_workspace_id
      name               = "MonitoringAccount1"
    }
  }
  data_flow {
    streams      = ["Microsoft-PrometheusMetrics"]
    destinations = ["MonitoringAccount1"]
  }
  data_sources {
    prometheus_forwarder {
      streams = ["Microsoft-PrometheusMetrics"]
      name    = "PrometheusDataSource"
    }
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [tags["ResourceCreatedOn"]]
  }
}

resource "azurerm_monitor_data_collection_rule_association" "prom" {
  name                    = "MSProm-${azurerm_kubernetes_cluster.aks.name}"
  target_resource_id      = azurerm_kubernetes_cluster.aks.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.prom.id
}
