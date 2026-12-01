# -----------------------------------------------------------------------------
# providers.tf : fournisseurs Azure et Entra
# -----------------------------------------------------------------------------
# Comme infra/platform : authentification par la session "az login", abonnement
# lu dans ARM_SUBSCRIPTION_ID (jamais écrit dans le repo public).
#   $env:ARM_SUBSCRIPTION_ID = az account show --query id -o tsv

provider "azurerm" {
  features {}
}

# Utilise aussi la session "az login". Lire un groupe ne demande aucun rôle
# d'administration Entra.
provider "azuread" {}
