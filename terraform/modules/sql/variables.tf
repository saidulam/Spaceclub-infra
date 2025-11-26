variable "sql_srv_name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "administrator_login" {
  type = string
}

variable "administrator_login_password" {
  type = string
}

variable "administrator_azuread_object_id" {
  type    = string
  default = null
}

variable "administrator_azuread_username" {
  type    = string
  default = null
}

variable "create_catalog" {
  type    = bool
  default = true
}

variable "source_catalog_db_id" {
  type = string
}

variable "source_base_tenant_db_id" {
  type = string
}

variable "pool_sku" {
  type    = number
  default = 50
}

variable "pool_db_max_capacity" {
  type    = number
  default = 20
}

variable "pool_max_size_gb" {
  type    = number
  default = 50
}

variable "failover_name" {
  type    = string
  default = null
}

variable "failover_partner_id" {
  type    = string
  default = null
}

variable "whitelist_ips" {
  type    = map(string)
  default = {}
}

variable "log_analytics_workspace_id" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
