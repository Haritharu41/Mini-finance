variable "location" {
  description = "Azure region where all resources will be created"
  type        = string
  default     = "centralindia"
}

variable "resource_group_name" {
  description = "Name of the Azure Resource Group"
  type        = string
  default     = "rg-mini-finance"
}

variable "admin_username" {
  description = "Admin user on the VM (used for SSH and Ansible)"
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  description = "Path to your SSH public key file on the control machine"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
  # NEVER put the key content directly in code → it ends up in Git history!
}

variable "vm_size" {
  description = "Azure VM SKU (size)"
  type        = string
  default     = "Standard_D2als_v6"
}