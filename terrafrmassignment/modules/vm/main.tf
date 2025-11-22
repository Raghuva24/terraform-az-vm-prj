locals {
  vm_name  = "${var.name_prefix}-winvm"
  nic_name = "${var.name_prefix}-nic"
  pip_name = "${var.name_prefix}-pip"
}

resource "azurerm_public_ip" "pip" {
  name                = local.pip_name
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "nic" {
  name                = local.nic_name
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "ipconfig"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }

  //network_security_group_id = var.nsg_id
}

resource "azurerm_windows_virtual_machine" "vm" {
  name                  = local.vm_name
  resource_group_name   = var.resource_group_name
  location              = var.location
  size                  = var.vm_size
  admin_username        = var.admin_username
  admin_password        = var.admin_password
  network_interface_ids = [azurerm_network_interface.nic.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    name                 = "${local.vm_name}-osdisk"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2019-Datacenter"
    version   = "latest"
  }

  /*boot_diagnostics {
    enabled = true
  }*/
}

resource "azurerm_virtual_machine_extension" "custom_script" {
  name                 = "${local.vm_name}-cse"
  //location             = var.location
  //resource_group_name  = var.resource_group_name
  virtual_machine_id   = azurerm_windows_virtual_machine.vm.id
  publisher            = "Microsoft.Compute"
  type                 = "CustomScriptExtension"
  type_handler_version = "1.10"

  settings = jsonencode({
    fileUris = var.file_sas_urls
  })

  protected_settings = jsonencode({
    commandToExecute = "powershell -ExecutionPolicy Unrestricted -File setup.ps1"
  })
}

//output "vm_id" {
  //value = azurerm_windows_virtual_machine.vm.id
//}

//output "public_ip" {
  //value = azurerm_public_ip.pip.ip_address
//}

//output "private_ip" {
  //value = azurerm_network_interface.nic.private_ip_address
//}
