variable "suffix" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "log_analytics_workspace_id" {
  type = string
}

variable "waf_mode" {
  type    = string
  default = "Detection"
}

variable "fd_env1_name" {
  type = string
}

variable "fd_env1_tls_cert_name" {
  type    = string
  default = null
}

variable "fd_env1_key_vault_rg" {
  type    = string
  default = null
}

variable "fd_env1_key_vault_name" {
  type    = string
  default = null
}

variable "fd_env1_url" {
  type = string
}

variable "fd_env1_pls1" {
  type = string
}

variable "fd_env1_pls1_rg" {
  type = string
}

variable "fd_env1_pls1_location" {
  type = string
}

variable "fd_env1_pls2" {
  type    = string
  default = null
}

variable "fd_env1_pls2_rg" {
  type    = string
  default = null
}

variable "fd_env1_pls2_location" {
  type    = string
  default = null
}

variable "fd_env1_pls2_enabled" {
  type    = bool
  default = true
}

variable "fd_env1_content_rg" {
  type = string
}

variable "fd_env1_content_blob" {
  type = string
}

variable "fd_env1_whitelist_cors" {
  type    = list(string)
  default = []
}

variable "fd_env2_name" {
  type    = string
  default = null
}

variable "fd_env2_tls_cert_name" {
  type    = string
  default = null
}

variable "fd_env2_key_vault_rg" {
  type    = string
  default = null
}

variable "fd_env2_key_vault_name" {
  type    = string
  default = null
}

variable "fd_env2_url" {
  type    = string
  default = null
}

variable "fd_env2_pls1" {
  type    = string
  default = null
}

variable "fd_env2_pls1_rg" {
  type    = string
  default = null
}

variable "fd_env2_pls1_location" {
  type    = string
  default = null
}

variable "fd_env2_pls2" {
  type    = string
  default = null
}

variable "fd_env2_pls2_rg" {
  type    = string
  default = null
}

variable "fd_env2_pls2_location" {
  type    = string
  default = null
}

variable "fd_env2_pls2_enabled" {
  type    = bool
  default = true
}

variable "fd_env2_content_rg" {
  type    = string
  default = null
}

variable "fd_env2_content_blob" {
  type    = string
  default = null
}

variable "fd_env2_whitelist_cors" {
  type    = list(string)
  default = []
}

variable "fd_whitelist_ips" {
  type    = list(string)
  default = []
}

variable "fd_limit_rate" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
