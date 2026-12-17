# -----------------------------------------------------------------------------
# providers.tf
# -----------------------------------------------------------------------------
# export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
}
