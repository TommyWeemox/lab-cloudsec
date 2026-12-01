output "role_definition_id" {
  description = "ID de la définition du rôle Lab VM Operator."
  value       = azurerm_role_definition.lab_vm_operator.role_definition_resource_id
}

output "assigned_group" {
  description = "Groupe qui reçoit le rôle."
  value       = data.azuread_group.vm_operators.display_name
}
