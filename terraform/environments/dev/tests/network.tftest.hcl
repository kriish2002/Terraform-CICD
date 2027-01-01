mock_provider "azurerm" {}

run "network_contract" {
  command = plan

  variables {
    resource_groups = {
      demo = {
        name     = "rg-test"
        location = "eastus"
        tags     = { Environment = "test" }
      }
    }
    vnets = {
      demo = {
        name                = "vnet-test"
        location            = "eastus"
        resource_group_name = "rg-test"
        address_space       = ["10.10.0.0/16"]
        tags                = { Environment = "test" }
      }
    }
    subnets = {
      demo = {
        name                = "subnet-test"
        resource_group_name = "rg-test"
        vnet_key            = "demo"
        address_prefixes    = ["10.10.1.0/24"]
      }
    }
  }

  assert {
    condition     = output.resource_groups["demo"].name == "rg-test"
    error_message = "Resource group name must match the input."
  }

  assert {
    condition     = output.vnets["demo"].tags["Environment"] == "test"
    error_message = "VNet tags must be propagated."
  }

  assert {
    condition     = output.subnets["demo"].virtual_network_name == "vnet-test"
    error_message = "Subnet must reference the intended VNet."
  }
}

run "network_without_subnets" {
  command = plan

  variables {
    resource_groups = {
      demo = {
        name     = "rg-test"
        location = "eastus"
      }
    }
    vnets = {
      demo = {
        name                = "vnet-test"
        location            = "eastus"
        resource_group_name = "rg-test"
        address_space       = ["10.10.0.0/16"]
      }
    }
    subnets = {}
  }

  assert {
    condition     = length(output.subnets) == 0
    error_message = "An empty subnet map must not create subnets."
  }

  assert {
    condition     = output.vnets["demo"].name == "vnet-test"
    error_message = "The VNet must still be planned without subnets."
  }
}
