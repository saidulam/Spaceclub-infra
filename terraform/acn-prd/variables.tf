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
variable "uk_dr_k8s_version" {}

variable "eu_vnet_address_space" {}

variable "eu_dr_vnet_address_space" {}

variable "us_vnet_address_space" {}

variable "us_dr_vnet_address_space" {}

variable "au_vnet_address_space" {}

variable "au_dr_vnet_address_space" {}

variable "source_maps_uri" {}

variable "df_snowflake_account" {}
variable "df_snowflake_warehouse" {}
variable "df_snowflake_database" {}
variable "df_snowflake_user" {}
variable "df_snowflake_role" {}

variable "fd_stg_url" {}
variable "fd_stg_tls_cert_name" {}
variable "fd_stg_key_vault_rg" {}
variable "fd_stg_key_vault_name" {}
variable "fd_env1_pls1_rg" {}
variable "fd_stg_pls1" {}
variable "fd_stg_content_rg" {}
variable "fd_stg_content_blob" {}
variable "fd_stg_whitelist_cors" {}
variable "fd_prd_url" {}
variable "fd_prd_tls_cert_name" {}
variable "fd_prd_key_vault_rg" {}
variable "fd_prd_key_vault_name" {}
variable "fd_prd_pls1" {}
variable "fd_prd_pls2" {}
variable "fd_prd_content_rg" {}
variable "fd_prd_content_blob" {}
variable "fd_prd_whitelist_cors" {}

variable "tags" {
  type = map(string)
}
