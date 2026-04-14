
# CONCEPT: Outputs are how Terraform EXPOSES values after apply.
# You run "terraform output public_ip" → you get the IP.
# You then paste this IP into ansible/inventory.ini.
# In real automation you'd script this with: 
#   IP=$(terraform output -raw public_ip)
# ─────────────────────────────────────────────────────────────────────────────
output "public_ip" {
  description = "Public IP of the VM — paste this into ansible/inventory.ini"
  value       = azurerm_linux_virtual_machine.main.public_ip_address
}

output "admin_username" {
  description = "Username for SSH and Ansible"
  value       = var.admin_username
}
