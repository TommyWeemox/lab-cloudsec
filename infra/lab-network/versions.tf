# -----------------------------------------------------------------------------
# versions.tf : versions et state (racine infra/lab-network, sprint Réseau)
# -----------------------------------------------------------------------------
# Sprint Réseau = S07 (hub-and-spoke, NSG, ASG, Bastion, flow logs) et S10
# (Azure Firewall et egress contrôlé). Apply en début de session, destroy à la fin
# (ADR-002). Le state a sa propre clé dans le compte de state existant.

terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-lab-tfstate-frc"
    storage_account_name = "stlabtfstate7242f4"
    container_name       = "tfstate"
    key                  = "lab-network.tfstate"
    use_azuread_auth     = true
  }
}
