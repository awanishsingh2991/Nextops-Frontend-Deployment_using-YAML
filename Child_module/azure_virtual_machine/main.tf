resource "azurerm_network_security_group" "vm" {
  for_each = var.virtual_machines

  name                = each.key
  location            = each.value.location
  resource_group_name = each.value.resource_group_name

  dynamic "security_rule" {
    for_each = {
      ssh = {
        name              = "allow-ssh"
        priority          = 100
        source_port_range = "*"
        destination_port  = "22"
        source_address    = each.value.ssh_allowed_cidr
      }
      http = {
        name              = "allow-http"
        priority          = 110
        source_port_range = "*"
        destination_port  = "80"
        source_address    = "*"
      }
    }

    content {
      name                       = security_rule.value.name
      priority                   = security_rule.value.priority
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = security_rule.value.source_port_range
      destination_port_range     = security_rule.value.destination_port
      source_address_prefix      = security_rule.value.source_address
      destination_address_prefix = "*"
    }
  }
}

resource "azurerm_network_interface" "vm" {
  for_each = var.virtual_machines

  name                = each.key
  location            = each.value.location
  resource_group_name = each.value.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_ids[each.value.subnet_name]
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = var.public_ip_ids[each.value.public_ip_name]
  }
}

resource "azurerm_network_interface_security_group_association" "vm" {
  for_each = var.virtual_machines

  network_interface_id      = azurerm_network_interface.vm[each.key].id
  network_security_group_id = azurerm_network_security_group.vm[each.key].id
}

resource "azurerm_linux_virtual_machine" "vm" {
  for_each = var.virtual_machines

  name                            = each.key
  resource_group_name             = each.value.resource_group_name
  location                        = each.value.location
  size                            = each.value.vm_size
  admin_username                  = each.value.admin_username
  admin_password                  = each.value.admin_password
  disable_password_authentication = false
  network_interface_ids           = [azurerm_network_interface.vm[each.key].id]

  depends_on = [
    azurerm_network_interface_security_group_association.vm
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = each.value.image_offer
    sku       = each.value.image_sku
    version   = "latest"
  }
}