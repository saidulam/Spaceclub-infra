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

variable "acn_vnet_rg" {}
variable "acn_vnet_name" {}
variable "acn_vms" {}

variable "k8s_admin" {}
variable "k8s_key" {}

variable "uk_vnet_address_space" {}
variable "uk_vpn_address_space" {}
variable "uk_k8s_version" {}

variable "uk_dr_vnet_address_space" {}

variable "eu_vnet_address_space" {}

variable "eu_dr_vnet_address_space" {}

variable "us_vnet_address_space" {}

variable "us_dr_vnet_address_space" {}

variable "au_vnet_address_space" {}

variable "au_dr_vnet_address_space" {}

variable "prd_uk_rg_name" {}
variable "prd_uk_uaidentity_name" {}

variable "source_maps_uri" {}

variable "df_tenant_id" {}
variable "df_snowflake_account" {}
variable "df_snowflake_warehouse" {}
variable "df_snowflake_database" {}
variable "df_snowflake_user" {}
variable "df_snowflake_role" {}

variable "tags" {
  type = map(string)
}
