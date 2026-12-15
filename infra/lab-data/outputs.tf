output "key_vault" { value = azurerm_key_vault.this.name }
output "key_vault_key_versionless" { value = azurerm_key_vault_key.cmk.versionless_id }
output "storage_account" { value = azurerm_storage_account.cmk.name }
output "sql_server_fqdn" { value = azurerm_mssql_server.this.fully_qualified_domain_name }
output "sql_database" { value = azurerm_mssql_database.app.name }
