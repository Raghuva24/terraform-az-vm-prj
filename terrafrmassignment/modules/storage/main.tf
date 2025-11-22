locals {
  sa_name = lower("${var.name_prefix}sa${substr(replace(uuid(), "-", ""), 0, 8)}")
}

resource "azurerm_storage_account" "storage" {
  name                     = local.sa_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  //allow_blob_public_access = false
  is_hns_enabled           = false
}

resource "azurerm_storage_container" "container" {
  name                  = var.container_name
  storage_account_name  = azurerm_storage_account.storage.name
  container_access_type = "private"
}

resource "azurerm_storage_blob" "blobs" {
  for_each               = var.blobs
  name                   = each.key
  storage_account_name   = azurerm_storage_account.storage.name
  storage_container_name = azurerm_storage_container.container.name
  type                   = "Block"
  //content                = each.value
}

data "azurerm_storage_account_sas" "sas" {
  connection_string = azurerm_storage_account.storage.primary_connection_string

  https_only = true
  start      = timeadd(timestamp(), "-5m")
  expiry     = timeadd(timestamp(), "24h")

  # Required in v3.x — MUST include all services
  services {
    blob  = true
    file  = false
    queue = false
    table = false
  }

  # Required in v3.x — MUST include all resource types
  resource_types {
    service   = true
    container = true
    object    = true
  }

  # Required in v3.x — MUST specify every permission field
  permissions {
    add     = false
    create  = false
    delete  = false
    filter  = false     # <-- NEW REQUIRED FIELD
    list    = false
    process = false
    read    = true      # <-- you only need read
    tag     = false
    update  = false
    write   = false
  }
}


locals {
  blob_base_url = "${azurerm_storage_account.storage.primary_blob_endpoint}${azurerm_storage_container.container.name}"
}

output "storage_account_name" {
  value = azurerm_storage_account.storage.name
}

output "container_name" {
  value = azurerm_storage_container.container.name
}

output "blob_base_url" {
  value = local.blob_base_url
}

/*output "sas_token" {
  value     = "?${data.azurerm_storage_account_sas.sas.sas}"
  sensitive = true
}*/
