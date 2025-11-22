variable "location" {
  description = "Azure region"
  type        = string
  default     = "centralus"
}

variable "resource_group_name" {
  description = "Resource Group name"
  type        = string
  default     = "rg-terraform-vm-sample"
}

variable "name_prefix" {
  description = "Name prefix for resources"
  type        = string
  default     = "demo"
}

variable "admin_username" {
  description = "Windows admin username"
  type        = string
  default     = "azureadmin"
}

variable "admin_password" {
  description = "Windows admin password (use terraform.tfvars or secret manager)"
  type        = string
  sensitive   = true
}

variable "vm_size" {
  description = "VM size"
  type        = string
  default     = "Standard_B2s"
}

variable "address_space" {
  description = "VNet address space"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_prefixes" {
  description = "Subnet prefixes"
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

variable "storage_container_name" {
  description = "Blob container name"
  type        = string
  default     = "files"
}
