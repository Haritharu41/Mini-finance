resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "main" {
  name                = "vnet-mini-finance"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
}

resource "azurerm_subnet" "main" {
  name                 = "subnet-mini-finance"
  resource_group_name  = azurerm_resource_group.main.name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_network_security_group" "main" {
  name                = "nsg-mini-finance"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  # Rule 1: Allow SSH from anywhere so you can connect from your laptop
  security_rule {
    name                       = "Allow-SSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"          # source port is random, always use *
    destination_port_range     = "22"
    source_address_prefix      = "*"          # In prod: lock to your IP only
    destination_address_prefix = "*"
  }

  # Rule 2: Allow HTTP so the browser can reach the site
  security_rule {
    name                       = "Allow-HTTP"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "main" {
  subnet_id                 = azurerm_subnet.main.id
  network_security_group_id = azurerm_network_security_group.main.id
}

resource "azurerm_public_ip" "main" {
  name                = "pip-mini-finance"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  allocation_method   = "Static"
  sku                 = "Standard"    # Standard SKU required when using Standard Load Balancer later
}

resource "azurerm_network_interface" "main" {
  name                = "nic-mini-finance"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.main.id
    private_ip_address_allocation = "Dynamic"  # private IP inside the VNet
    public_ip_address_id          = azurerm_public_ip.main.id
  }
}


resource "azurerm_linux_virtual_machine" "main" {
  name                = "vm-mini-finance"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  size                = var.vm_size

  # The NIC we created above — this is how the VM gets network access
  network_interface_ids = [azurerm_network_interface.main.id]

  admin_username = var.admin_username

  # CONCEPT: disable_password_authentication = true
  # This FORCES SSH key-only login. No one can brute-force a password
  # because there IS no password. This is the production-correct pattern.
  # Pair this with the admin_ssh_key block below.
  disable_password_authentication = true

  admin_ssh_key {
    username   = var.admin_username
    # file() reads the key from disk at plan/apply time
    # trimspace() removes trailing newlines that break validation
    public_key = trimspace(file(var.ssh_public_key_path))
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"  # cheapest disk type, fine for demo
  }

  # Ubuntu 22.04 LTS image — run: az vm image list --offer UbuntuServer --all
  # to see available images
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}