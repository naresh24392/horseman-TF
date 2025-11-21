resource "azurerm_network_interface" "nic" {
  name                = "${var.name}-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                  = var.name
  resource_group_name   = var.resource_group_name
  location              = var.location
  size                  = var.vm_size
  admin_username        = var.admin_username
  network_interface_ids = [azurerm_network_interface.nic.id]

  # Password authentication enabled
  admin_password                  = var.admin_password
  disable_password_authentication = false

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-focal"
    sku       = "20_04-lts"
    version   = "latest"
  }
}

# Public IP for Windows VM (optional; needed to RDP from internet)
resource "azurerm_public_ip" "win_vm_pip" {
  name                = "${var.name}-win-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku = "Standard"
  allocation_method   = "Static"
}

# NIC for Windows VM
resource "azurerm_network_interface" "win_nic" {
  name                = "${var.name}-win-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.win_vm_pip.id
  }
}

# Windows VM
resource "azurerm_windows_virtual_machine" "win_vm" {
  name                  = "${var.name}-win"
  resource_group_name   = var.resource_group_name
  location              = var.location
  size                  = var.vm_size
  network_interface_ids = [azurerm_network_interface.win_nic.id]

  admin_username = var.admin_username
  admin_password = var.admin_password

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    name                 = "${var.name}-win-osdisk"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2019-Datacenter"   # or "2022-datacenter"
    version   = "latest"
  }

  # optional, set timezone for Windows
  timezone = "India Standard Time"

  tags = {
    os   = "windows"
    role = "vm"
  }
}
