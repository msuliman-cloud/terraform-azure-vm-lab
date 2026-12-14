terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>4.0.0"
    }
  }
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  features {}
  
  client_id       = "......"
  client_secret   = "......"
  tenant_id       = "......"
  subscription_id = "......"
  
}
resource "azurerm_resource_group" "proud" {
  name     = "proud"
  location = "West Europe"
}
resource "azurerm_network_security_group" "proud" {
  name                = "acceptanceTestSecurityGroup1"
  location            = azurerm_resource_group.proud.location
  resource_group_name = azurerm_resource_group.proud.name

  security_rule {
    name                       = "allow_RDP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  
  }
}
resource "azurerm_virtual_network" "proud" {
  name                = "proud-virtual-network"
  address_space       = ["192.168.0.0/16"]
  location            = azurerm_resource_group.proud.location
  resource_group_name = azurerm_resource_group.proud.name
}

resource "azurerm_subnet" "data_subnet" {
  name                 = "data_subnet"
  resource_group_name  = azurerm_resource_group.proud.name
  virtual_network_name = azurerm_virtual_network.proud.name
  address_prefixes     = ["192.168.1.0/24"]
}
resource "azurerm_subnet" "web_subnet" {
  name                 = "web_subnet"
  resource_group_name  = azurerm_resource_group.proud.name
  virtual_network_name = azurerm_virtual_network.proud.name
  address_prefixes     = ["192.168.2.0/24"]
}
resource "azurerm_subnet_network_security_group_association" "data_subnet"{
subnet_id       =azurerm_subnet.data_subnet.id
network_security_group_id =azurerm_network_security_group.proud.id
}
resource "azurerm_subnet_network_security_group_association" "web_subnet"{
subnet_id       = azurerm_subnet.web_subnet.id
network_security_group_id =azurerm_network_security_group.proud.id
}

resource "azurerm_network_interface" "vm_interface" {
  name                = "vm-nic"
  location            = azurerm_resource_group.proud.location
  resource_group_name = azurerm_resource_group.proud.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.data_subnet.id
    private_ip_address_allocation = "Dynamic"
  }
}
resource "azurerm_windows_virtual_machine" "pdc" {
  name                = "pdc"
  resource_group_name = azurerm_resource_group.proud.name
  location            = azurerm_resource_group.proud.location
  size                = "Standard_D2alds_v6"
  admin_username      = "......"
  admin_password      = "......"
  network_interface_ids = [
    azurerm_network_interface.vm_interface.id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-Datacenter-g2"
    version   = "latest"
  }
}



