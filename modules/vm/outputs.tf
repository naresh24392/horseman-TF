output "vm_id" {
  value = azurerm_linux_virtual_machine.vm.id
}

output "nic_id" {
  value = azurerm_network_interface.nic.id
}

output "win_vm_public_ip" {
  value = azurerm_public_ip.win_vm_pip.ip_address
}