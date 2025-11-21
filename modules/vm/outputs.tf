output "win_vm_public_ips" {
  description = "List of public IP addresses for Windows VMs"
  value       = azurerm_public_ip.win_vm_pip[*].ip_address
}

output "win_vm_ids" {
  description = "List of Windows VM IDs (empty if none)"
  value       = azurerm_windows_virtual_machine.win_vm[*].id
}

output "win_nic_ids" {
  description = "List of Windows NIC IDs (empty if none)"
  value       = azurerm_network_interface.win_nic[*].id
}

output "vm_id" {
  description = "First Windows VM id (empty if none)"
  value       = length(azurerm_windows_virtual_machine.win_vm) > 0 ? azurerm_windows_virtual_machine.win_vm[0].id : ""
}

output "nic_id" {
  description = "First Windows NIC id (empty if none)"
  value       = length(azurerm_network_interface.win_nic) > 0 ? azurerm_network_interface.win_nic[0].id : ""
}
