variable "resource_groups" {
  description = "Map of Resource Groups to create"
  type = map(object({
    name     = string
    location = string
    tags     = optional(map(string), {})
  }))

  validation {
    condition = alltrue([
      for rg in values(var.resource_groups) :
      length(trimspace(rg.name)) > 0 && length(trimspace(rg.location)) > 0
    ])
    error_message = "Each resource group must have a non-empty name and location."
  }
}
