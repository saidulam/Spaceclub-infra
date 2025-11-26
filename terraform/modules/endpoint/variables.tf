variable "srv_name" {
  type = string
}

variable "srv_id" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "dns_resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "dns_zone_name" {
  type = string
}

variable "network_vnet_id" {
  type = string
}

variable "endpoint_subnet_id" {
  type = string
}

variable "tags" {
  type = map(any)
}

variable "subresource_names" {
  type = list(string)
}
