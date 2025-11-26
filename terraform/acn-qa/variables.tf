variable "env" {}
variable "suffix" {}

variable "dbadmin" {}
variable "dbadmin_azuread_object_id" {}
variable "dbadmin_azuread_username" {}

variable "dbadmin_password" {
  description = "SQL Server admin password"
  type        = string
  sensitive   = true
}

variable "acn_vms" {}

variable "int_uk_rg_name" {}
variable "int_uk_vnet_name" {}

variable "source_maps_uri" {}

variable "tags" {
  type = map(string)
}
