# -----------------------------------------------------------------------------
# providers.tf
# -----------------------------------------------------------------------------
# Authentification par la session "az login", abonnement lu dans
# ARM_SUBSCRIPTION_ID (jamais écrit dans le dépôt public) :
#   $env:ARM_SUBSCRIPTION_ID = az account show --query id -o tsv

provider "azurerm" {
  features {
    resource_group {
      # Le destroy échoue si un groupe contient encore une ressource créée hors
      # Terraform : c'est voulu, cela signale une dérive à corriger.
      prevent_deletion_if_contains_resources = true
    }
  }
}
