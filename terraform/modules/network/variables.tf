variable "suffix" {
  type = string
}

variable "vnet_name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "vnet_address_space" {
  type = string
}

variable "vpc_flow_logs_storage_id" {
  type = string
}

variable "network_watcher_name" {
  type = string
}

variable "network_watcher_rg_name" {
  type = string
}

variable "lb_ips" {
  type    = list(string)
  default = []
}

variable "nat_gateway_public_ip_id" {
  type    = string
  default = null
}

variable "vpn_gateway_public_ip_id" {
  type    = string
  default = null
}

variable "vpn_address_space" {
  type    = string
  default = null
}

variable "enable_egress_smtp" {
  type    = bool
  default = false
}

variable "whitelist_regions" {
  type    = list(string)
  default = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
