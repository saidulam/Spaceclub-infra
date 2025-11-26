variable "k8s_name" {
  type = string
}

variable "k8s_dns_prefix" {
  type = string
}

variable "k8s_resource_group_name" {
  type = string
}

variable "k8s_version" {
  type = string
}

variable "k8_private_dns_zone_id" {
  type = string
}

variable "k8s_admin" {
  type = string
}

variable "k8s_key" {
  type = string
}

variable "resource_group_location" {
  type = string
}
variable "resource_group_name" {
  type = string
}

variable "k8s_node_subnet_id" {
  type = string
}

variable "k8s_kubelet_uai_client_id" {
  type = string
}

variable "k8s_kubelet_uai_principal_id" {
  type = string
}

variable "k8s_kubelet_uai_id" {
  type = string
}

variable "k8s_uai_id" {
  type = string
}

variable "k8s_node_count_min" {
  type    = number
  default = 1
}

variable "k8s_node_count_max" {
  type    = number
  default = 4
}

variable "k8s_node_count_initial" {
  type    = number
  default = 2
}

variable "k8s_default_node_vm_size" {
  type    = string
  default = "Standard_D2d_v5"
}

variable "k8s_default_node_disk_size" {
  type    = number
  default = 75
}

variable "k8s_worker_node_vm_size" {
  type    = string
  default = "Standard_D2d_v5"
}

variable "k8s_worker_node_disk_size" {
  type    = number
  default = 75
}

variable "k8s_node_max_pods" {
  type    = number
  default = 50
}

variable "k8s_enable_auto_scaling" {
  type    = bool
  default = false
}

variable "k8s_log_analytics_workspace_id" {
  type = string
}

variable "k8s_log_analytics_workspace_location" {
  type    = string
  default = null
}

variable "k8s_log_analytics_workspace_resource_group_name" {
  type    = string
  default = null
}

variable "k8s_monitor_workspace_id" {
  type = string
}

variable "azuread_tenant_id" {
  type = string
}

variable "azuread_admin_group_ids" {
  type    = list(string)
  default = []
}

variable "tags" {
  type = map(string)
}
