variable "dns_zone_name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "vnets" {
  type    = map(string)
  default = {}
}

variable "external_resource_group_name" {
  type    = string
  default = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
