# -----------------------------------------------------------------------------
# versions.tf : racine infra/lab-data (sprint Données : Key Vault, CMK, Azure SQL)
# -----------------------------------------------------------------------------
# Prérequis : infra/lab-network déployé (VNet app et sous-réseau des private
# endpoints). Apply en début de session, destroy en fin de session, AVANT le
# destroy de lab-network (les private endpoints occupent son sous-réseau).

terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.12"
    }
  }

  backend "azurerm" {
    resource_group_name  = "rg-lab-tfstate-frc"
    storage_account_name = "stlabtfstate7242f4"
    container_name       = "tfstate"
    key                  = "lab-data.tfstate"
    use_azuread_auth     = true
  }
}
