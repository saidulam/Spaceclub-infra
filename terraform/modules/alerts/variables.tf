variable "env" {
  type = string
}

variable "resource_group_location" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "app_insights_id" {
  type = string
}

variable "expiration_alerts" {
  type    = bool
  default = true
}

variable "availability_alerts" {
  type    = bool
  default = false
}

variable "exceptions_alerts" {
  type    = bool
  default = false
}

variable "tags" {
  type = map(string)
}
