# -----------------------------------------------------------------------------
# sql.tf : Azure SQL durci (S13)
# -----------------------------------------------------------------------------
# Entra uniquement (aucune authentification SQL), TDE en CMK avec rotation
# automatique, accès public refusé, private endpoint, audit vers Log Analytics.
# Defender for SQL (Advanced Threat Protection) : activé au niveau du serveur par
# la politique d'alerte ci-dessous. L'évaluation des vulnérabilités en mode
# express n'est pas exposée par azurerm : à activer dans le portail si besoin.

resource "azurerm_mssql_server" "this" {
  name                          = "sql-lab-data-${local.suffix}"
  location                      = azurerm_resource_group.data.location
  resource_group_name           = azurerm_resource_group.data.name
  version                       = "12.0"
  minimum_tls_version           = "1.2"
  public_network_access_enabled = false

  azuread_administrator {
    login_username              = var.sql_admin_upn
    object_id                   = data.azurerm_client_config.current.object_id
    azuread_authentication_only = true
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.cmk.id]
  }
  primary_user_assigned_identity_id = azurerm_user_assigned_identity.cmk.id

  tags       = local.tags
  depends_on = [time_sleep.rbac]

  # La clé TDE est gérée par azurerm_mssql_server_transparent_data_encryption.
  # Sans ce ignore_changes, Terraform tente de remettre l'attribut à null et le
  # provider plante ("expected 2 or 3 path segments").
  lifecycle {
    ignore_changes = [transparent_data_encryption_key_vault_key_id]
  }
}

resource "azurerm_mssql_server_transparent_data_encryption" "this" {
  server_id             = azurerm_mssql_server.this.id
  key_vault_key_id      = azurerm_key_vault_key.cmk.id
  auto_rotation_enabled = true
}

resource "azurerm_mssql_database" "app" {
  name           = "sqldb-lab-app"
  server_id      = azurerm_mssql_server.this.id
  sku_name       = "Basic"
  max_size_gb    = 2
  zone_redundant = false
  tags           = local.tags

  depends_on = [azurerm_mssql_server_transparent_data_encryption.this]
}

# --- Audit du serveur vers Log Analytics ---------------------------------------
# Méthode Azure : audit étendu avec log_monitoring_enabled, puis paramètre de
# diagnostic sur la base master (catégorie SQLSecurityAuditEvents).
resource "azurerm_mssql_server_extended_auditing_policy" "this" {
  server_id              = azurerm_mssql_server.this.id
  log_monitoring_enabled = true
}

resource "azurerm_monitor_diagnostic_setting" "sql_audit" {
  name                       = "diag-sql-audit"
  target_resource_id         = "${azurerm_mssql_server.this.id}/databases/master"
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.platform.id

  enabled_log {
    category = "SQLSecurityAuditEvents"
  }

  depends_on = [azurerm_mssql_database.app, azurerm_mssql_server_extended_auditing_policy.this]
}

# --- Private endpoint SQL -----------------------------------------------------
resource "azurerm_private_dns_zone" "sql" {
  name                = "privatelink.database.windows.net"
  resource_group_name = azurerm_resource_group.data.name
  tags                = local.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "sql_app" {
  name                  = "link-vnet-app"
  resource_group_name   = azurerm_resource_group.data.name
  private_dns_zone_name = azurerm_private_dns_zone.sql.name
  virtual_network_id    = data.azurerm_virtual_network.app.id
}

resource "azurerm_private_endpoint" "sql" {
  name                = "pe-sql-lab-data"
  location            = azurerm_resource_group.data.location
  resource_group_name = azurerm_resource_group.data.name
  subnet_id           = data.azurerm_subnet.pe.id
  tags                = local.tags

  private_service_connection {
    name                           = "pec-sql-lab-data"
    private_connection_resource_id = azurerm_mssql_server.this.id
    subresource_names              = ["sqlServer"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.sql.id]
  }
}

# --- Defender for SQL au niveau du serveur ------------------------------------
# Alertes : injection SQL, connexion inhabituelle (IP, application, lieu),
# brute force. Coût d'environ 15 USD par mois au prorata, coupé au destroy.
resource "azurerm_mssql_server_security_alert_policy" "this" {
  resource_group_name = azurerm_resource_group.data.name
  server_name         = azurerm_mssql_server.this.name
  state               = "Enabled"
  retention_days      = 0
}
