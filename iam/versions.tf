# -----------------------------------------------------------------------------
# versions.tf : versions exigées et emplacement du state (racine iam/)
# -----------------------------------------------------------------------------
# Racine dédiée aux rôles custom Azure (S06, E2 et E3). Son state est séparé
# (iam.tfstate) : elle est appliquée à la main par tom.admin après activation
# PIM d'Owner. Le pipeline n'a pas le droit de créer des définitions de rôles.

terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    # azuread lit les objets Entra (ici le groupe GG-VM-Operators).
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.0"
    }
  }

  # Même compte de state que infra/platform, avec une clé (un blob) dédiée.
  backend "azurerm" {
    resource_group_name  = "rg-lab-tfstate-frc"
    storage_account_name = "stlabtfstate7242f4"
    container_name       = "tfstate"
    key                  = "iam.tfstate"
    use_azuread_auth     = true
  }
}
