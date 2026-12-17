# -----------------------------------------------------------------------------
# aci.tf : Juice Shop en conteneur, IP privée uniquement
# -----------------------------------------------------------------------------

resource "azurerm_container_group" "juice" {
  name                = "aci-lab-juice"
  location            = azurerm_resource_group.app.location
  resource_group_name = azurerm_resource_group.app.name
  os_type             = "Linux"
  ip_address_type     = "Private"
  subnet_ids          = [azurerm_subnet.aci.id]
  restart_policy      = "Always"
  tags                = local.tags

  container {
    name   = "juice-shop"
    image  = local.juice_image
    cpu    = 1
    memory = 1.5

    ports {
      port     = local.juice_port
      protocol = "TCP"
    }
  }
}
