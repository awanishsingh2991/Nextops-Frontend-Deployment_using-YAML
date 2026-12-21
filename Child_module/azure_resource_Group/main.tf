resource "azurerm_resource_group" "rg1" {
    for_each = var.resource_group_name
    name = each.value.rgname
    location = each.value.location 
}