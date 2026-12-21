module "resource_group" {
  source              = "../../Child_module/azure_resource_Group"
  resource_group_name = var.resource_group_name
}

module "virtual_network" {
  source               = "../../Child_module/azure_virtual_network"
  virtual_network_name = var.virtual_network_name

  depends_on = [module.resource_group]
}

module "subnet" {
  source      = "../../Child_module/azure_subnet"
  subnet_name = var.subnet_name

  depends_on = [module.virtual_network]
}

module "public_ip" {
  source           = "../../Child_module/azure_public_ip"
  virtual_machines = var.virtual_machines

  depends_on = [module.resource_group]
}

module "virtual_machine" {
  source           = "../../Child_module/azure_virtual_machine"
  virtual_machines = var.virtual_machines
  subnet_ids       = module.subnet.subnet_ids
  public_ip_ids    = module.public_ip.public_ip_ids

  depends_on = [module.subnet, module.public_ip]
}