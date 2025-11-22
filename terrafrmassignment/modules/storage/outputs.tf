/*output "storage_account_name" {
  value = azurerm_storage_account.storage.name
}

output "container_name" {
  value = azurerm_storage_container.container.name
}*/

/*output "blob_base_url" {
  value = "${azurerm_storage_account.storage.primary_blob_endpoint}${azurerm_storage_container.container.name}"
}*/

output "sas_token" {
  value     = "?${data.azurerm_storage_account_sas.sas.sas}"
  sensitive = true
}

