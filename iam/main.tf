data "azurerm_subscription" "current" {}

# Le groupe est créé dans le portail (S06 partie A) : on le lit, on ne le gère pas.
data "azuread_group" "vm_operators" {
  display_name     = "GG-VM-Operators"
  security_enabled = true
}

# POINT DE LECTURE 1 : la liste blanche d'actions.
# Tout ce qui n'est pas listé est refusé. Pas de delete, pas de write (donc pas de
# modification de taille, de disque ou de réseau), pas de runCommand ni de
# connexion. "deallocate" arrête la VM ET sa facturation de calcul, contrairement
# à "powerOff" qui garde la VM allouée.
resource "azurerm_role_definition" "lab_vm_operator" {
  name        = "Lab VM Operator"
  scope       = data.azurerm_subscription.current.id
  description = "Lire, démarrer, arrêter et redémarrer des VM. Ni suppression ni modification."

  permissions {
    actions = [
      "Microsoft.Resources/subscriptions/resourceGroups/read",
      "Microsoft.Compute/virtualMachines/read",
      "Microsoft.Compute/virtualMachines/instanceView/read",
      "Microsoft.Compute/virtualMachines/start/action",
      "Microsoft.Compute/virtualMachines/powerOff/action",
      "Microsoft.Compute/virtualMachines/deallocate/action",
      "Microsoft.Compute/virtualMachines/restart/action",
    ]
    not_actions = []
  }

  # POINT DE LECTURE 2 : où le rôle peut être attribué.
  # Limité à l'abonnement du lab : impossible de l'attribuer ailleurs.
  assignable_scopes = [
    data.azurerm_subscription.current.id,
  ]
}

# POINT DE LECTURE 3 : attribution à un groupe, jamais à une personne.
# Retirer quelqu'un du groupe (ou une revue d'accès) lui retire le rôle.
resource "azurerm_role_assignment" "vm_operators" {
  scope              = data.azurerm_subscription.current.id
  role_definition_id = azurerm_role_definition.lab_vm_operator.role_definition_resource_id
  principal_id       = data.azuread_group.vm_operators.object_id
  principal_type     = "Group"
  description        = "S06 E2 : opérateurs VM du lab"
}
