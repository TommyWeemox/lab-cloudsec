# -----------------------------------------------------------------------------
# firewall.tf : Azure Firewall Basic et egress contrôlé (S10)
# -----------------------------------------------------------------------------
# Coût horaire : var.enable_firewall = true seulement le temps des tests S10,
# puis destroy. Faire les preuves Network Watcher de S07 AVANT de l'activer :
# la route par défaut vers le pare-feu change les résultats de next-hop.

resource "azurerm_public_ip" "firewall" {
  for_each = var.enable_firewall ? toset(["data", "mgmt"]) : toset([])

  name                = "pip-${var.project}-fw-${each.key}-${local.location_short}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.tags
}

resource "azurerm_firewall_policy" "hub" {
  count = var.enable_firewall ? 1 : 0

  name                = "afwp-${var.project}-hub-${local.location_short}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  sku                 = "Basic"
  tags                = local.tags
}

# Liste blanche de sortie : seules les mises à jour Ubuntu et les dépôts
# Microsoft sont joignables depuis les spokes. Tout le reste est refusé par
# défaut (un pare-feu Azure refuse ce qu'aucune règle n'autorise).
resource "azurerm_firewall_policy_rule_collection_group" "egress" {
  count = var.enable_firewall ? 1 : 0

  name               = "rcg-egress"
  firewall_policy_id = azurerm_firewall_policy.hub[0].id
  priority           = 200

  application_rule_collection {
    name     = "allow-updates"
    priority = 200
    action   = "Allow"

    rule {
      name              = "ubuntu-and-microsoft-repos"
      source_addresses  = [local.vnets.app.cidr, local.vnets.data.cidr]
      destination_fqdns = ["ubuntu.com", "*.ubuntu.com", "packages.microsoft.com"]

      protocols {
        type = "Http"
        port = 80
      }
      protocols {
        type = "Https"
        port = 443
      }
    }
  }
}

resource "azurerm_firewall" "hub" {
  count = var.enable_firewall ? 1 : 0

  name                = "afw-${var.project}-hub-${local.location_short}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Basic"
  firewall_policy_id  = azurerm_firewall_policy.hub[0].id
  tags                = local.tags

  ip_configuration {
    name                 = "data"
    subnet_id            = azurerm_subnet.firewall.id
    public_ip_address_id = azurerm_public_ip.firewall["data"].id
  }

  # Le niveau Basic exige une interface de gestion séparée.
  management_ip_configuration {
    name                 = "mgmt"
    subnet_id            = azurerm_subnet.firewall_mgmt.id
    public_ip_address_id = azurerm_public_ip.firewall["mgmt"].id
  }

  depends_on = [azurerm_firewall_policy_rule_collection_group.egress]
}

# Route par défaut des spokes vers le pare-feu : tout le trafic sortant (et
# spoke à spoke) passe par lui. Sans règle réseau entre spokes, ce trafic est
# refusé : l'isolement de E4 tient toujours.
resource "azurerm_route_table" "spokes" {
  count = var.enable_firewall ? 1 : 0

  name                          = "rt-${var.project}-spokes-${local.location_short}"
  location                      = azurerm_resource_group.network.location
  resource_group_name           = azurerm_resource_group.network.name
  bgp_route_propagation_enabled = false
  tags                          = local.tags

  route {
    name                   = "default-via-firewall"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = azurerm_firewall.hub[0].ip_configuration[0].private_ip_address
  }
}

resource "azurerm_subnet_route_table_association" "spokes" {
  for_each = var.enable_firewall ? toset(["app-workload", "data-workload"]) : toset([])

  subnet_id      = azurerm_subnet.workload[each.key].id
  route_table_id = azurerm_route_table.spokes[0].id
}

# Journaux du pare-feu vers le workspace du socle, en tables dédiées
# (AZFWApplicationRule, AZFWNetworkRule...) : base des détections de S24.
data "azurerm_log_analytics_workspace" "platform" {
  name                = var.log_analytics_workspace.name
  resource_group_name = var.log_analytics_workspace.resource_group_name
}

resource "azurerm_monitor_diagnostic_setting" "firewall" {
  count = var.enable_firewall ? 1 : 0

  name                           = "diag-afw-to-law"
  target_resource_id             = azurerm_firewall.hub[0].id
  log_analytics_workspace_id     = data.azurerm_log_analytics_workspace.platform.id
  log_analytics_destination_type = "Dedicated"

  enabled_log {
    category_group = "allLogs"
  }
}
