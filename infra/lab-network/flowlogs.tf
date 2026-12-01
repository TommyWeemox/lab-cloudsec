# -----------------------------------------------------------------------------
# flowlogs.tf : journalisation des flux des trois réseaux (S07 E8)
# -----------------------------------------------------------------------------
# Prérequis : le Network Watcher de la région existe (voir README). Azure le crée
# automatiquement à la première création de réseau dans la région.

data "azurerm_subscription" "current" {}

data "azurerm_network_watcher" "this" {
  name                = var.network_watcher_name
  resource_group_name = var.network_watcher_resource_group
}

resource "azurerm_storage_account" "flowlogs" {
  # Nom unique mondial : préfixe + 6 caractères de l'ID d'abonnement (même règle
  # que le compte de state). 19 caractères, sous la limite de 24.
  name                     = "st${var.project}flow${substr(data.azurerm_subscription.current.subscription_id, 0, 6)}"
  location                 = azurerm_resource_group.network.location
  resource_group_name      = azurerm_resource_group.network.name
  account_tier             = "Standard"
  account_replication_type = "LRS"

  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false

  # Écart assumé et à vérifier en séance : le service flow logs écrit avec les
  # clés du compte. Le passer à false et observer si les journaux arrivent encore.
  shared_access_key_enabled = true

  network_rules {
    default_action = "Deny"
    bypass         = ["AzureServices"] # Network Watcher est un service Microsoft approuvé
  }

  tags = local.tags
}

resource "azurerm_network_watcher_flow_log" "vnet" {
  for_each = azurerm_virtual_network.this

  name                 = "fl-${each.value.name}"
  network_watcher_name = data.azurerm_network_watcher.this.name
  resource_group_name  = data.azurerm_network_watcher.this.resource_group_name
  location             = var.location

  # VNet flow logs : un journal par réseau entier, successeur des NSG flow logs.
  target_resource_id = each.value.id
  storage_account_id = azurerm_storage_account.flowlogs.id
  enabled            = true
  version            = 2

  retention_policy {
    enabled = true
    days    = 7
  }

  tags = local.tags
}
