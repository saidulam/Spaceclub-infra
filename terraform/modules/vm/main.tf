resource "azurerm_network_interface" "vm" {
  name                = "${var.vm_name}-nic"
  resource_group_name = var.resource_group_name
  location            = var.resource_group_location
  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.public_ip_id
  }
  tags = var.tags
}

resource "azurerm_network_interface_security_group_association" "vm" {
  count                     = var.nsg_id != "" ? 1 : 0
  network_interface_id      = azurerm_network_interface.vm.id
  network_security_group_id = var.nsg_id
}

resource "azurerm_windows_virtual_machine" "vm" {
  count                 = var.vm_os == "Windows" ? 1 : 0
  name                  = var.vm_name
  resource_group_name   = var.resource_group_name
  location              = var.resource_group_location
  size                  = var.vm_size
  admin_username        = var.vmadmin_username
  admin_password        = var.vmadmin_password
  custom_data           = base64encode("${file("${path.module}/Install-BaseTools.ps1")}")
  provision_vm_agent    = true
  network_interface_ids = [azurerm_network_interface.vm.id]
  source_image_id       = var.vm_image_id
  patch_assessment_mode = "AutomaticByPlatform"
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = var.vm_storage_type
    disk_size_gb         = var.vm_storage_size
  }
  dynamic "source_image_reference" {
    for_each = var.vm_image_id == null ? { count = 1 } : {}
    content {
      publisher = "MicrosoftWindowsServer"
      offer     = "WindowsServer"
      sku       = "2019-Datacenter"
      version   = "latest"
    }
  }
  additional_unattend_content {
    setting = "AutoLogon"
    content = "<AutoLogon><Password><Value>${var.vmadmin_password}</Value></Password><Enabled>true</Enabled><LogonCount>1</LogonCount><Username>${var.vmadmin_username}</Username></AutoLogon>"
  }
  additional_unattend_content {
    setting = "FirstLogonCommands"
    content = file("${path.module}/FirstLoginCommand.xml")
  }
  boot_diagnostics {
    storage_account_uri = null
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [custom_data, additional_unattend_content]
  }
  depends_on = [azurerm_network_interface.vm]
}

resource "azurerm_virtual_machine_extension" "ama_windows" {
  count                      = var.vm_os == "Windows" ? 1 : 0
  name                       = "AzureMonitorWindowsAgent"
  virtual_machine_id         = azurerm_windows_virtual_machine.vm[0].id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorWindowsAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true
  tags                       = var.tags
}


resource "azurerm_linux_virtual_machine" "vm" {
  count               = var.vm_os == "Linux" ? 1 : 0
  name                = var.vm_name
  resource_group_name = var.resource_group_name
  location            = var.resource_group_location
  size                = var.vm_size
  admin_username      = var.vmadmin_username
  admin_ssh_key {
    username = var.vmadmin_username
    // https://pswstate.devbridge.net/pid=16954
    public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQChQbX2DoVO8HSSRqXJL/chfPiglEVECOKXljaO83E0OtNci66oYjgJypABiFgMQpxXFDMM1ZWla4zy9kTGH49sNZUoGFtmZ+2svICjkvngMlWSOGsNVrH00HfLdQ6SB3NEWzMXVJJMDoG4Lo5uOIlKJLqIZA9Q1G+iseE3pQaWoty4N8f6m9y76VgN1lpwbVOE5VyG43lBEut53w2PoL9kgZ8p6CcA3oylCGBshfz1hfpIPxr8OIeotOeBfabmTuYiLLp1+GUOPR/ubvcLrTCu9KTK3l1cFdgM6qqdbyljwuS0ooycT9EgA4opViOSVuY4GzBKboJB7pjQpA9uovNR YSCQ"
  }
  custom_data           = base64encode("${file("${path.module}/cloud-init.yml")}")
  provision_vm_agent    = true
  network_interface_ids = [azurerm_network_interface.vm.id]
  source_image_id       = var.vm_image_id
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = var.vm_storage_type
  }
  dynamic "source_image_reference" {
    for_each = var.vm_image_id == null ? { count = 1 } : {}
    content {
      publisher = "Canonical"
      offer     = "0001-com-ubuntu-server-focal"
      sku       = "20_04-lts-gen2"
      version   = "latest"
    }
  }
  boot_diagnostics {
    storage_account_uri = null
  }
  tags = var.tags
  lifecycle {
    ignore_changes = [custom_data, source_image_id, source_image_reference, size]
  }
  depends_on = [azurerm_network_interface.vm]
}

resource "azurerm_virtual_machine_extension" "ama_linux" {
  count                      = var.vm_os == "Linux" ? 1 : 0
  name                       = "AzureMonitorLinuxAgent"
  virtual_machine_id         = azurerm_linux_virtual_machine.vm[0].id
  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorLinuxAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
  automatic_upgrade_enabled  = true
  tags                       = var.tags
}
