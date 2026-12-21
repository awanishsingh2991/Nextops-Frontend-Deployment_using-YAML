# # Example values only. Replace names, region, CIDRs, and public IP before use.
# # Set admin_password in the VM object before applying; do not commit real passwords.

# resource_group_name = {
#   prod = {
#     rgname   = "nextops-prod-rg"
#     location = "qatarcentral"
#   }
# }

# virtual_network_name = {
#   prod = {
#     vnetname      = "nextops-prod-vnet"
#     rgname        = "nextops-prod-rg"
#     location      = "qatarcentral"
#     address_space = ["10.2.0.0/16"]
#   }
# }

# subnet_name = {
#   prod = {
#     subnetname       = "nextops-prod-subnet"
#     rgname           = "nextops-prod-rg"
#     vnetname         = "nextops-prod-vnet"
#     address_prefixes = ["10.2.1.0/24"]
#   }
# }

# virtual_machines = {
#   linux01 = {
#     resource_group_name  = "nextops-prod-rg"
#     location             = "qatarcentral"
#     virtual_network_name = "nextops-prod-vnet"
#     subnet_name          = "nextops-prod-subnet"
#     public_ip_name       = "new-prod-public-ip"
#     vm_size              = "Standard_D2alds_v7"
#     image_offer          = "ubuntu-24_04-lts"
#     image_sku            = "server"
#     admin_username       = "azureuser22"
#     admin_password       = "Awanish12345"
#     ssh_allowed_cidr     = "198.51.100.10/32"
#   }
# }