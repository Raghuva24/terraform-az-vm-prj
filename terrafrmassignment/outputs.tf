output "resource_group" {
  value = azurerm_resource_group.rg.name
}

output "vm_public_ip" {
  value = module.vm.public_ip
}

output "storage_account" {
  value = module.storage.storage_account_name
}
