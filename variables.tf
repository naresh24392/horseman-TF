variable "location" {
  type    = string
  default = "East US"
}

variable "rg_name" {
  type    = string
  default = "rg-alert-demo"
}

variable "vm_admin_username" {
  type    = string
  default = "azureuser"
}

variable "vm_admin_password" {
  type      = string
  sensitive = true
}

variable "alert_email" {
  type    = string
  default = "narescs24@gmail.com"
}

variable "allowed_rdp_cidr" {
  description = "CIDR allowed for RDP to Windows VMs"
  type        = string
}