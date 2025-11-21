# resource "azurerm_network_interface" "nic" {
#   name                = "${var.name}-nic"
#   location            = var.location
#   resource_group_name = var.resource_group_name

#   ip_configuration {
#     name                          = "internal"
#     subnet_id                     = var.subnet_id
#     private_ip_address_allocation = "Dynamic"
#     public_ip_address_id          = azurerm_public_ip.vm_pip.id
#   }
# }

# resource "azurerm_public_ip" "vm_pip" {
#   name                = "${var.name}-pip"
#   location            = var.location
#   resource_group_name = var.resource_group_name
#   allocation_method   = "Dynamic"
# }

# resource "azurerm_linux_virtual_machine" "vm" {
#   name                  = var.name
#   resource_group_name   = var.resource_group_name
#   location              = var.location
#   size                  = var.vm_size
#   admin_username        = var.admin_username
#   network_interface_ids = [azurerm_network_interface.nic.id]

#   # Password authentication enabled
#   admin_password                  = var.admin_password
#   disable_password_authentication = false

#   os_disk {
#     caching              = "ReadWrite"
#     storage_account_type = "Standard_LRS"
#   }

#   source_image_reference {
#     publisher = "Canonical"
#     offer     = "0001-com-ubuntu-server-focal"
#     sku       = "20_04-lts"
#     version   = "latest"
#   }
# }

# Public IP for Windows VM (optional; needed to RDP from internet)
resource "azurerm_public_ip" "win_vm_pip" {
  count               = var.win_vm_count
  name                = "${var.name}-win-${count.index}-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  allocation_method   = "Static"
}

# NIC for Windows VM
resource "azurerm_network_interface" "win_nic" {
  count               = var.win_vm_count
  name                = "${var.name}-win-${count.index}-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.win_vm_pip[count.index].id
  }
}

resource "azurerm_network_interface_security_group_association" "win_nic_nsg_assoc" {
  count                     = var.win_vm_count
  network_interface_id      = azurerm_network_interface.win_nic[count.index].id
  network_security_group_id = azurerm_network_security_group.win_nsg[count.index].id

  depends_on = [
    azurerm_network_security_group.win_nsg
  ]
}

# Windows VM
resource "azurerm_windows_virtual_machine" "win_vm" {
  count = var.win_vm_count

  name                = "${var.name}-win-${count.index}"
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = var.vm_size

  network_interface_ids = [
    azurerm_network_interface.win_nic[count.index].id
  ]

  admin_username = var.admin_username
  admin_password = var.admin_password

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
    name                 = "${var.name}-win-osdisk-${count.index}"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2019-Datacenter"
    version   = "latest"
  }

  timezone = "India Standard Time"

  tags = {
    os   = "windows"
    role = "vm"
  }
}

resource "azurerm_network_security_group" "win_nsg" {
  count               = var.win_vm_count
  name                = "${var.name}-win-${count.index}-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name

  security_rule {
    name                       = "Allow-RDP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    # Accepts single CIDR like "49.207.18.150/32" or "0.0.0.0/0"
    source_address_prefix      = var.allowed_rdp_cidr
    destination_address_prefix = "*"
    description                = "Allow RDP from allowed_rdp_cidr"
  }
}

