variable "name" {
  type = string
}

variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "admin_username" {
  type = string
}

variable "vm_size" { 
  type    = string
  default = "Standard_B1s" 
}

variable "admin_password" {
  description = "Admin password for the VM. Required when creating VM with password authentication. Use a strong password (at least 12 chars)."
  type        = string
  sensitive   = true
}

variable "win_vm_count" {
  type    = number
  default = 2   # change to 2, 3, etc.
}

variable "allowed_rdp_cidr" {
  description = "CIDR allowed for RDP to Windows VMs"
  type        = string
}