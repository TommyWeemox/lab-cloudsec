# -----------------------------------------------------------------------------
# network.tf : subnets dédiés dans le VNet app (S14)
# -----------------------------------------------------------------------------
# 10.20.2.0/26    intégration App Service (sortant), délégué Microsoft.Web
# 10.20.2.128/27  ACI, délégué Microsoft.ContainerInstance
# 10.20.3.0/24    Application Gateway, dédié (aucune autre ressource autorisée)

resource "azurerm_subnet" "appint" {
  name                 = "snet-lab-appint-frc"
  resource_group_name  = local.rg_network
  virtual_network_name = local.vnet_app
  address_prefixes     = ["10.20.2.0/26"]

  delegation {
    name = "appservice"
    service_delegation {
      name    = "Microsoft.Web/serverFarms"
      actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
    }
  }
}

resource "azurerm_subnet" "aci" {
  name                 = "snet-lab-aci-frc"
  resource_group_name  = local.rg_network
  virtual_network_name = local.vnet_app
  address_prefixes     = ["10.20.2.128/27"]

  # Sortie Internet nécessaire pour tirer l'image depuis Docker Hub.
  # En prod : ACR privé ou NAT Gateway.
  default_outbound_access_enabled = true

  delegation {
    name = "aci"
    service_delegation {
      name    = "Microsoft.ContainerInstance/containerGroups"
      actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
    }
  }
}

resource "azurerm_subnet" "appgw" {
  name                            = "snet-lab-appgw-frc"
  resource_group_name             = local.rg_network
  virtual_network_name            = local.vnet_app
  address_prefixes                = ["10.20.3.0/24"]
  service_endpoints               = ["Microsoft.Web"]
  default_outbound_access_enabled = true
}
