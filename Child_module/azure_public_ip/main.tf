resource "azurerm_public_ip" "pip" {
  for_each = var.virtual_machines

  name                = each.value.public_ip_name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

output "public_ip_ids" {
  value = {
    for public_ip in values(azurerm_public_ip.pip) : public_ip.name => public_ip.id
  }
}
