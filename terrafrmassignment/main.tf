locals {
  prefix = var.name_prefix
}

resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

module "network" {
  source              = "./modules/network"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  name_prefix         = local.prefix
  address_space       = var.address_space
  subnet_prefixes     = var.subnet_prefixes
}

module "storage" {
  source              = "./modules/storage"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  name_prefix         = local.prefix
  container_name      = var.storage_container_name

  # blobs map: name -> content
  blobs = {
    "testfile.txt" = "This is a test file uploaded by Terraform at ${timestamp()}."
    "setup.ps1"    = <<-POWERSHELL
      # setup.ps1 - executed by CustomScriptExtension on the VM
      Write-Host "Running setup.ps1 (will copy testfile.txt to C:\temp\downloaded)"
      $srcLocal = Join-Path $PSScriptRoot "testfile.txt"
      $destDir = "C:\temp\downloaded"
      New-Item -Path $destDir -ItemType Directory -Force | Out-Null
      if (Test-Path $srcLocal) {
        Copy-Item -Path $srcLocal -Destination (Join-Path $destDir "testfile.txt") -Force
        Write-Host "Copied testfile.txt to $destDir"
      } else {
        Write-Host "testfile.txt not found in $PSScriptRoot - trying to download via blob URL if provided"
        exit 1
      }
    POWERSHELL
  }
}

module "vm" {
  source              = "./modules/vm"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  name_prefix         = local.prefix
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  vm_size             = var.vm_size

  subnet_id = module.network.subnet_id
  nsg_id    = module.network.nsg_id

  # file SAS URLs - module.storage provides blob_base_url and sas_token
  file_sas_urls = [
    "${module.storage.blob_base_url}/testfile.txt${module.storage.sas_token}",
    "${module.storage.blob_base_url}/setup.ps1${module.storage.sas_token}"
  ]
}
