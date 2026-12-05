output "resource_group_name" {
  value = azurerm_resource_group.unifind.name
}

output "vm_name" {
  value = azurerm_linux_virtual_machine.unifind.name
}

output "public_ip" {
  value = azurerm_public_ip.unifind.ip_address
}

output "ssh_username" {
  value = var.admin_username
}
