variable "resource_group_name" {
  type = string
}

variable "resource_group_location" {
  type = string
}

variable "vm_os" {
  type = string
  validation {
    condition     = contains(["Windows", "Linux"], var.vm_os)
    error_message = "Allowed values for vm_os are \"Windows\" or \"Linux\"."
  }
}

variable "vm_name" {
  type = string
}

variable "vm_size" {
  type    = string
  default = "Standard_B2s"
}

variable "vm_storage_type" {
  type    = string
  default = "StandardSSD_LRS"
}

variable "vm_storage_size" {
  type    = number
  default = 128
}

variable "vm_image_id" {
  type    = string
  default = null
}

variable "vmadmin_username" {
  type = string
}

variable "vmadmin_password" {
  type    = string
  default = null
}

variable "subnet_id" {
  type = string
}

variable "nsg_id" {
  type    = string
  default = ""
}

variable "public_ip_id" {
  type    = string
  default = null
}

variable "tags" {
  type = map(string)
}
