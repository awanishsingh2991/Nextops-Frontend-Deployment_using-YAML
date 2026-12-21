resource "azurerm_subnet" "subnet1" {
  for_each = var.subnet_name

  name                 = each.value.subnetname
  resource_group_name  = each.value.rgname
  virtual_network_name = each.value.vnetname
  address_prefixes     = each.value.address_prefixes
}

output "subnet_ids" {
  value = {
    for subnet in values(azurerm_subnet.subnet1) : subnet.name => subnet.id
  }
}