# -----------------------------------------------------------------------------
# versions.tf : racine infra/lab-app (sprint Plateformes : Juice Shop derrière WAF)
# -----------------------------------------------------------------------------
# Prérequis : infra/lab-network déployé (VNet app, Log Analytics de la plateforme).
# Apply en début de séance, destroy en fin de séance, AVANT le destroy de
# lab-network (les subnets de cette racine sont dans le VNet app).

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
    key                  = "lab-app.tfstate"
    use_azuread_auth     = true
  }
}
