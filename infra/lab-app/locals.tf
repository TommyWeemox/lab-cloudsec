# -----------------------------------------------------------------------------
# locals.tf
# -----------------------------------------------------------------------------

locals {
  location    = "francecentral"
  rg_network  = "rg-lab-network-frc"
  vnet_app    = "vnet-lab-app-frc"
  juice_image = "docker.io/bkimminich/juice-shop:latest"
  juice_port  = 3000

  tags = {
    owner       = "tom"
    project     = "lab-cloudsec"
    bloc        = "b2"
    cost-center = "lab"
    lifecycle   = "ephemeral"
    data-class  = "internal"
  }
}

data "azurerm_virtual_network" "app" {
  name                = local.vnet_app
  resource_group_name = local.rg_network
}

data "azurerm_log_analytics_workspace" "platform" {
  name                = "law-lab-platform-frc"
  resource_group_name = "rg-lab-platform-frc"
}

resource "azurerm_resource_group" "app" {
  name     = "rg-lab-app-frc"
  location = local.location
  tags     = local.tags
}
