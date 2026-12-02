# -----------------------------------------------------------------------------
# outputs.tf : valeurs utiles aux tests (README)
# -----------------------------------------------------------------------------

output "resource_groups" {
  description = "Groupes de ressources créés."
  value       = [azurerm_resource_group.network.name, azurerm_resource_group.compute.name]
}

output "vnets" {
  description = "Réseaux virtuels et leur plage."
  value       = { for k, v in azurerm_virtual_network.this : v.name => one(v.address_space) }
}

output "vm_name" {
  description = "Nom de la VM de test (vide si enable_compute = false)."
  value       = try(azurerm_linux_virtual_machine.test[0].name, null)
}

output "vm_private_ip" {
  description = "Adresse privée de la VM de test."
  value       = var.enable_compute ? local.vm_private_ip : null
}

output "firewall_private_ip" {
  description = "Adresse privée du pare-feu (vide si enable_firewall = false)."
  value       = try(azurerm_firewall.hub[0].ip_configuration[0].private_ip_address, null)
}

output "flowlogs_storage_account" {
  description = "Compte qui reçoit les flow logs."
  value       = azurerm_storage_account.flowlogs.name
}
