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

variable "fd_int_url" {}
variable "fd_int_tls_cert_name" {}
variable "fd_int_pls1" {}
variable "fd_int_whitelist_cors" {}
variable "fd_qa_url" {}
variable "fd_qa_tls_cert_name" {}
variable "fd_qa_key_vault_rg" {}
variable "fd_qa_key_vault_name" {}
variable "fd_qa_pls1" {}
variable "fd_qa_content_rg" {}
variable "fd_qa_content_blob" {}
variable "fd_qa_whitelist_cors" {}

variable "tags" {
  type = map(string)
}
