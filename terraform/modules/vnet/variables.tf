variable "vnets" {
  description = "Map of Virtual Networks"
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    address_space       = list(string)
    tags                = optional(map(string), {})
  }))

  validation {
    condition = alltrue([
      for vnet in values(var.vnets) : length(vnet.address_space) > 0 && alltrue([
        for cidr in vnet.address_space : can(cidrhost(cidr, 0))
      ])
    ])
    error_message = "Every VNet requires at least one valid CIDR."
  }
}

variable "subnets" {
  description = "Map of Subnets"
  type = map(object({
    name                = string
    resource_group_name = string
    vnet_key            = string
    address_prefixes    = list(string)
  }))
  default = {}

  validation {
    condition = alltrue([
      for subnet in values(var.subnets) : try(
        lower(subnet.resource_group_name) == lower(var.vnets[subnet.vnet_key].resource_group_name),
        false
      )
    ])
    error_message = "Each subnet must reference an existing VNet key in the same resource group."
  }

  validation {
    condition = alltrue([
      for subnet in values(var.subnets) : length(subnet.address_prefixes) > 0 && alltrue([
        for cidr in subnet.address_prefixes : can(cidrhost(cidr, 0))
      ])
    ])
    error_message = "Every subnet requires at least one valid CIDR."
  }
}
