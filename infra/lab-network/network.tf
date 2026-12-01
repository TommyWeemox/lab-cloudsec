# -----------------------------------------------------------------------------
# network.tf : groupes de ressources, réseaux, sous-réseaux, peerings (S07 E1 à E4)
# -----------------------------------------------------------------------------

resource "azurerm_resource_group" "network" {
  name     = "rg-${var.project}-network-${local.location_short}"
  location = var.location
  tags     = local.tags
}

resource "azurerm_resource_group" "compute" {
  name     = "rg-${var.project}-compute-${local.location_short}"
  location = var.location
  tags     = local.tags
}

resource "azurerm_virtual_network" "this" {
  for_each = local.vnets

  name                = "vnet-${var.project}-${each.key}-${local.location_short}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  address_space       = [each.value.cidr]
  tags                = local.tags
}

# --- Hub : sous-réseaux réservés aux séances suivantes (E2) -------------------
# Les noms GatewaySubnet, AzureFirewallSubnet et AzureFirewallManagementSubnet
# sont imposés par Azure : la passerelle et le pare-feu refusent tout autre nom.

resource "azurerm_subnet" "gateway" {
  name                 = "GatewaySubnet"
  resource_group_name  = azurerm_resource_group.network.name
  virtual_network_name = azurerm_virtual_network.this["hub"].name
  address_prefixes     = ["10.10.0.0/27"]
}

resource "azurerm_subnet" "firewall" {
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.network.name
  virtual_network_name = azurerm_virtual_network.this["hub"].name
  address_prefixes     = ["10.10.0.64/26"]
}

resource "azurerm_subnet" "firewall_mgmt" {
  name                 = "AzureFirewallManagementSubnet"
  resource_group_name  = azurerm_resource_group.network.name
  virtual_network_name = azurerm_virtual_network.this["hub"].name
  address_prefixes     = ["10.10.0.128/26"]
}

# --- Sous-réseaux de charges et de Private Endpoints (E2, E3) ------------------
# POINT DE LECTURE 1 : default_outbound_access_enabled = false.
# Sans cette ligne, une VM sans IP publique sort quand même sur Internet par une
# adresse implicite fournie par Azure (« default outbound access »). Ici, aucune
# sortie n'existe tant qu'on n'en crée pas une explicitement (le pare-feu en S10).

locals {
  workload_subnets = {
    shared        = { vnet = "hub", cidr = "10.10.1.0/24" }
    app-workload  = { vnet = "app", cidr = "10.20.0.0/24" }
    app-pe        = { vnet = "app", cidr = "10.20.1.0/24" }
    data-workload = { vnet = "data", cidr = "10.30.0.0/24" }
    data-pe       = { vnet = "data", cidr = "10.30.1.0/24" }
  }
}

resource "azurerm_subnet" "workload" {
  for_each = local.workload_subnets

  name                            = "snet-${var.project}-${each.key}-${local.location_short}"
  resource_group_name             = azurerm_resource_group.network.name
  virtual_network_name            = azurerm_virtual_network.this[each.value.vnet].name
  address_prefixes                = [each.value.cidr]
  default_outbound_access_enabled = false
}

# --- Peerings hub <-> spokes, dans les deux sens (E4) --------------------------
# Les spokes ne sont pas appairés entre eux : le peering n'est pas transitif, donc
# app et data ne se voient pas, même s'ils sont tous deux reliés au hub.
# allow_forwarded_traffic laisse passer le trafic relayé par le pare-feu (S10).

locals {
  peerings = {
    hub-to-app  = { from = "hub", to = "app" }
    app-to-hub  = { from = "app", to = "hub" }
    hub-to-data = { from = "hub", to = "data" }
    data-to-hub = { from = "data", to = "hub" }
  }
}

resource "azurerm_virtual_network_peering" "this" {
  for_each = local.peerings

  name                         = "peer-${each.value.from}-to-${each.value.to}"
  resource_group_name          = azurerm_resource_group.network.name
  virtual_network_name         = azurerm_virtual_network.this[each.value.from].name
  remote_virtual_network_id    = azurerm_virtual_network.this[each.value.to].id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}
