variable "virtual_machines" {
  type = map(object({
    resource_group_name  = string
    location             = string
    virtual_network_name = string
    subnet_name          = string
    public_ip_name       = string
    vm_size              = string
    image_offer          = optional(string, "0001-com-ubuntu-server-jammy")
    image_sku            = optional(string, "22_04-lts-gen2")
    admin_username       = string
    admin_password       = string
    ssh_allowed_cidr     = string
  }))
}

variable "subnet_ids" {
  type = map(string)
}

variable "public_ip_ids" {
  type = map(string)
}