# -----------------------------------------------------------------------------
# providers.tf
# -----------------------------------------------------------------------------
# export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)

provider "azurerm" {
  # Les comptes de stockage ont la clé partagée désactivée : le provider doit
  # parler au plan de données avec Entra ID.
  storage_use_azuread = true

  features {
    key_vault {
      # Purge protection active : la purge est impossible, on ne la tente pas.
      purge_soft_delete_on_destroy    = false
      recover_soft_deleted_key_vaults = false
    }
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
}
