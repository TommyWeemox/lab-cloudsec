# -----------------------------------------------------------------------------
# keyvault.tf : coffre privé, clé CMK avec rotation, identité de chiffrement
# -----------------------------------------------------------------------------
# Les trois conditions d'une CMK (leçon du 4 décembre) :
#   1. rôle Crypto Service Encryption User POUR l'identité, SUR le coffre ;
#   2. exception réseau bypass = AzureServices ;
#   3. référence de clé sans version, ou rotation automatique côté service.

resource "azurerm_resource_group" "data" {
  name     = "rg-lab-data-frc"
  location = var.location
  tags     = local.tags
}

resource "azurerm_key_vault" "this" {
  name                       = "kv-lab-data-${local.suffix}"
  location                   = azurerm_resource_group.data.location
  resource_group_name        = azurerm_resource_group.data.name
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  purge_protection_enabled   = true
  soft_delete_retention_days = 7

  # Public filtré : seule ton IP (pour que Terraform crée la clé), plus les
  # services approuvés (stockage, SQL) et le private endpoint.
  public_network_access_enabled = true
  network_acls {
    default_action = "Deny"
    bypass         = "AzureServices"
    ip_rules       = [var.my_ip]
  }

  tags = local.tags
}

# Toi : gérer les clés (plan de données).
resource "azurerm_role_assignment" "me_crypto_officer" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Crypto Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}

# L'identité utilisée par le stockage et par SQL pour envelopper leurs DEK.
resource "azurerm_user_assigned_identity" "cmk" {
  name                = "id-lab-cmk-data"
  location            = azurerm_resource_group.data.location
  resource_group_name = azurerm_resource_group.data.name
  tags                = local.tags
}

resource "azurerm_role_assignment" "cmk_encryption_user" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_user_assigned_identity.cmk.principal_id
}

# Propagation des rôles avant tout usage de la clé.
resource "time_sleep" "rbac" {
  depends_on      = [azurerm_role_assignment.me_crypto_officer, azurerm_role_assignment.cmk_encryption_user]
  create_duration = "120s"
}

resource "azurerm_key_vault_key" "cmk" {
  name         = "cmk-data"
  key_vault_id = azurerm_key_vault.this.id
  key_type     = "RSA"
  key_size     = 3072
  key_opts     = ["wrapKey", "unwrapKey"]

  rotation_policy {
    automatic {
      time_after_creation = "P90D"
    }
    expire_after         = "P1Y"
    notify_before_expiry = "P30D"
  }

  depends_on = [time_sleep.rbac]
}

# --- Private endpoint du coffre -------------------------------------------------
resource "azurerm_private_dns_zone" "vault" {
  name                = "privatelink.vaultcore.azure.net"
  resource_group_name = azurerm_resource_group.data.name
  tags                = local.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "vault_app" {
  name                  = "link-vnet-app"
  resource_group_name   = azurerm_resource_group.data.name
  private_dns_zone_name = azurerm_private_dns_zone.vault.name
  virtual_network_id    = data.azurerm_virtual_network.app.id
}

resource "azurerm_private_endpoint" "vault" {
  name                = "pe-kv-lab-data"
  location            = azurerm_resource_group.data.location
  resource_group_name = azurerm_resource_group.data.name
  subnet_id           = data.azurerm_subnet.pe.id
  tags                = local.tags

  private_service_connection {
    name                           = "pec-kv-lab-data"
    private_connection_resource_id = azurerm_key_vault.this.id
    subresource_names              = ["vault"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.vault.id]
  }
}
