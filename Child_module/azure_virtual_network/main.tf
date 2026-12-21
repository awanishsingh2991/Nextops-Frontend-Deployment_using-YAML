resource "azurerm_virtual_network" "vnet1" {
  for_each = var.virtual_network_name

  name                = each.value.vnetname
  resource_group_name = each.value.rgname
  location            = each.value.location
  address_space       = each.value.address_space
}