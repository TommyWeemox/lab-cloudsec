# -----------------------------------------------------------------------------
# storage.tf : compte de stockage chiffré par la CMK (crypto-shredding, Defender)
# -----------------------------------------------------------------------------

resource "azurerm_storage_account" "cmk" {
  name                            = "stlabcmk${local.suffix}"
  location                        = azurerm_resource_group.data.location
  resource_group_name             = azurerm_resource_group.data.name
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  https_traffic_only_enabled      = true
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.cmk.id]
  }

  customer_managed_key {
    key_vault_key_id          = azurerm_key_vault_key.cmk.versionless_id
    user_assigned_identity_id = azurerm_user_assigned_identity.cmk.id
  }

  tags       = local.tags
  depends_on = [time_sleep.rbac]
}

resource "azurerm_role_assignment" "me_blob_contributor" {
  scope                = azurerm_storage_account.cmk.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}
