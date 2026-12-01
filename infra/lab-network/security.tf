# -----------------------------------------------------------------------------
# security.tf : NSG et ASG (S07 E5)
# -----------------------------------------------------------------------------

# ASG = un groupe logique de cartes réseau. Les règles visent « les machines
# d'administration » au lieu d'une liste d'adresses IP à tenir à jour.
resource "azurerm_application_security_group" "admin" {
  name                = "asg-${var.project}-admin-${local.location_short}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  tags                = local.tags
}

# Un NSG par sous-réseau de charges, chacun terminé par un refus explicite.
# Sans la règle 4000, la règle par défaut AllowVnetInBound (65000) laisserait
# passer tout le trafic venant des réseaux appairés.
resource "azurerm_network_security_group" "workload" {
  for_each = toset(["shared", "app-workload", "data-workload"])

  name                = "nsg-${var.project}-${each.key}-${local.location_short}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  tags                = local.tags

  # POINT DE LECTURE 2 : SSH n'est autorisé que depuis Bastion Developer
  # (168.63.129.16) et seulement vers les membres de l'ASG d'administration.
  # Une VM du même sous-réseau qui n'est pas dans l'ASG reste injoignable.
  dynamic "security_rule" {
    for_each = each.key == "app-workload" ? [1] : []
    content {
      name                                       = "Allow-SSH-From-Bastion-To-AdminASG"
      priority                                   = 100
      direction                                  = "Inbound"
      access                                     = "Allow"
      protocol                                   = "Tcp"
      source_port_range                          = "*"
      destination_port_range                     = "22"
      source_address_prefix                      = local.bastion_developer_source
      destination_application_security_group_ids = [azurerm_application_security_group.admin.id]
    }
  }

  security_rule {
    name                       = "Deny-All-Inbound"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "workload" {
  for_each = azurerm_network_security_group.workload

  subnet_id                 = azurerm_subnet.workload[each.key].id
  network_security_group_id = each.value.id
}
