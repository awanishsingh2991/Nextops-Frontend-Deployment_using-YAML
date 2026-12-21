# # Example values only. Replace names, region, CIDRs, and public IP before use.
# # Set admin_password in the VM object before applying; do not commit real passwords.

# resource_group_name = {
#   qa = {
#     rgname   = "nextops-qa-rg"
#     location = "eastindia"
#   }
# }

# virtual_network_name = {
#   qa = {
#     vnetname      = "nextops-qa-vnet"
#     rgname        = "nextops-qa-rg"
#     location      = "eastindia"
#     address_space = ["10.1.0.0/16"]
#   }
# }

# subnet_name = {
#   qa = {
#     subnetname       = "nextops-qa-subnet"
#     rgname           = "nextops-qa-rg"
#     vnetname         = "nextops-qa-vnet"
#     address_prefixes = ["10.1.1.0/24"]
#   }
# }

# virtual_machines = {
#   linux01 = {
#     resource_group_name  = "nextops-qa-rg"
#     location             = "eastindia"
#     virtual_network_name = "nextops-qa-vnet"
#     subnet_name          = "nextops-qa-subnet"
#     public_ip_name       = "new-qa-public-ip"
#     vm_size              = "Standard_D3_v2"
#     image_offer          = "ubuntu-24_04-lts"
#     image_sku            = "server"
#     admin_username       = "azureuser33"
#     admin_password       = "Awanish12345"
#     ssh_allowed_cidr     = "198.51.100.10/32"
#   }
# }