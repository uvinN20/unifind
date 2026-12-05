resource "azurerm_resource_group" "unifind" {
  name     = "unifind-rg"
  location = var.location
  tags     = { project = "UniFind", environment = "demo" }
}

resource "azurerm_virtual_network" "unifind" {
  name                = "unifind-vnet"
  resource_group_name = azurerm_resource_group.unifind.name
  location            = azurerm_resource_group.unifind.location
  address_space       = ["10.42.0.0/16"]
}

resource "azurerm_subnet" "unifind" {
  name                 = "unifind-subnet"
  resource_group_name  = azurerm_resource_group.unifind.name
  virtual_network_name = azurerm_virtual_network.unifind.name
  address_prefixes     = ["10.42.1.0/24"]
}

resource "azurerm_network_security_group" "unifind" {
  name                = "unifind-nsg"
  resource_group_name = azurerm_resource_group.unifind.name
  location            = azurerm_resource_group.unifind.location

  security_rule {
    name                       = "SSHTrustedSource"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.ssh_source_cidr
    destination_address_prefix = "*"
  }
}

resource "azurerm_public_ip" "unifind" {
  name                = "unifind-public-ip"
  resource_group_name = azurerm_resource_group.unifind.name
  location            = azurerm_resource_group.unifind.location
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "unifind" {
  name                = "unifind-nic"
  resource_group_name = azurerm_resource_group.unifind.name
  location            = azurerm_resource_group.unifind.location

  ip_configuration {
    name                          = "primary"
    subnet_id                     = azurerm_subnet.unifind.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.unifind.id
  }
}

resource "azurerm_network_interface_security_group_association" "unifind" {
  network_interface_id      = azurerm_network_interface.unifind.id
  network_security_group_id = azurerm_network_security_group.unifind.id
}

resource "azurerm_linux_virtual_machine" "unifind" {
  name                            = "unifind-vm"
  resource_group_name             = azurerm_resource_group.unifind.name
  location                        = azurerm_resource_group.unifind.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.unifind.id]
  custom_data                     = filebase64("${path.module}/cloud-init.yaml")

  admin_ssh_key {
    username   = var.admin_username
    public_key = trimspace(file(pathexpand(var.ssh_public_key_path)))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
    disk_size_gb         = 32
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  depends_on = [azurerm_network_interface_security_group_association.unifind]
}
