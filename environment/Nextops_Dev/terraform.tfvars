# Example values only. Replace names, region, CIDRs, and public IP before use.
# Set admin_password in the VM object before applying; do not commit real passwords.

resource_group_name = {
  dev = {
    rgname   = "nextops-dev-rg"
    location = "qatarcentral"
  }
}

virtual_network_name = {
  dev = {
    vnetname      = "nextops-dev-vnet"
    rgname        = "nextops-dev-rg"
    location      = "qatarcentral"
    address_space = ["10.0.0.0/16"]
  }
}

subnet_name = {
  dev = {
    subnetname       = "nextops-dev-subnet"
    rgname           = "nextops-dev-rg"
    vnetname         = "nextops-dev-vnet"
    address_prefixes = ["10.0.1.0/24"]
  }
}

virtual_machines = {
  linux01 = {
    resource_group_name  = "nextops-dev-rg"
    location             = "qatarcentral"
    virtual_network_name = "nextops-dev-vnet"
    subnet_name          = "nextops-dev-subnet"
    public_ip_name       = "new-dev-public-ip"
    vm_size              = "Standard_D2alds_v7"
    image_offer          = "ubuntu-24_04-lts"
    image_sku            = "server"
    admin_username       = "azureuser11"
    admin_password       = "Awanish12345"
    ssh_allowed_cidr     = "49.47.133.19/32"
  }
}