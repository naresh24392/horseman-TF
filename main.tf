module "rg" {
  source   = "./modules/resource_group"
  name     = var.rg_name
  location = var.location
}

module "networks" {
  source              = "./modules/networks"
  resource_group_name = module.rg.name
  location            = var.location
  vnet_name           = "demo-vnet"
  address_space       = ["10.0.0.0/16"]
  subnet_name         = "default"
  subnet_prefix       = "10.0.1.0/24"
}

module "vm" {
  source              = "./modules/vm"
  name                = "demo-vm"
  resource_group_name = module.rg.name
  location            = var.location
  subnet_id           = module.networks.subnet_id
  admin_username      = var.vm_admin_username
  admin_password      = var.vm_admin_password
  vm_size             = "Standard_B1s"
  allowed_rdp_cidr    = var.allowed_rdp_cidr
}

terraform {
  backend "azurerm" {
    resource_group_name  = "rg-alert-demo"
    storage_account_name = "mystatestorageact"
    container_name       = "tfstate"
    key                  = "env-prod.terraform.tfstate"  # filename in container
  }
}
