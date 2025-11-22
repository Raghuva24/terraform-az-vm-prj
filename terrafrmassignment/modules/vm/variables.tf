variable "resource_group_name" { type = string }
variable "location" { type = string }
variable "name_prefix" { type = string }
variable "admin_username" { type = string }
variable "admin_password" {
     type = string
     sensitive = true
      }
variable "vm_size" { type = string }
variable "subnet_id" { type = string }
variable "nsg_id" { type = string }
variable "file_sas_urls" { type = list(string) }
