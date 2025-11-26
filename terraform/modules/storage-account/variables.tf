variable "storage_account_name" {
  type = string
}

variable "location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "access_tier" {
  type    = string
  default = "Hot"
}

variable "public_network" {
  type    = bool
  default = true
}

variable "shared_access_enabled" {
  type    = bool
  default = true
}

variable "static_website" {
  type    = bool
  default = false
}

variable "versioning" {
  type    = bool
  default = false
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "delete_after_days" {
  description = "Number of days to retain storage logs before deletion"
  type        = number
  default     = null
}
