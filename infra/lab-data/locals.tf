# -----------------------------------------------------------------------------
# locals.tf
# -----------------------------------------------------------------------------

resource "random_string" "suffix" {
  # Nouveau suffixe à chaque cycle apply / destroy : un coffre avec purge
  # protection reste réservé 7 jours après suppression.
  length  = 4
  upper   = false
  special = false
}

locals {
  suffix = random_string.suffix.result
  tags = {
    owner       = "tom"
    project     = "lab-cloudsec"
    bloc        = "b1"
    cost-center = "lab"
    lifecycle   = "ephemeral"
    data-class  = "confidential"
  }
}

data "azurerm_client_config" "current" {}

data "azurerm_subnet" "pe" {
  name                 = "snet-lab-app-pe-frc"
  virtual_network_name = "vnet-lab-app-frc"
  resource_group_name  = "rg-lab-network-frc"
}

data "azurerm_virtual_network" "app" {
  name                = "vnet-lab-app-frc"
  resource_group_name = "rg-lab-network-frc"
}

data "azurerm_log_analytics_workspace" "platform" {
  name                = "law-lab-platform-frc"
  resource_group_name = "rg-lab-platform-frc"
}
