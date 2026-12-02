# -----------------------------------------------------------------------------
# variables.tf
# -----------------------------------------------------------------------------

variable "project" {
  type        = string
  description = "Code court du projet, utilisé dans les noms."
  default     = "lab"
}

variable "bloc" {
  type        = string
  description = "Bloc de séances (tag bloc)."
  default     = "b1"

  validation {
    condition     = contains(["b1", "b2", "b3", "b4"], var.bloc)
    error_message = "bloc doit valoir b1, b2, b3 ou b4."
  }
}

variable "location" {
  type        = string
  description = "Région des ressources. France Central par défaut, autre région à justifier (conventions)."
  default     = "francecentral"

  validation {
    condition     = contains(["francecentral", "westeurope", "northeurope", "swedencentral"], var.location)
    error_message = "location doit valoir francecentral, westeurope, northeurope ou swedencentral."
  }
}

variable "enable_compute" {
  type        = bool
  description = "Crée la VM de test et Azure Bastion (Developer). false = réseau seul, sans coût de calcul."
  default     = true
}

variable "enable_firewall" {
  type        = bool
  description = "Crée Azure Firewall Basic et force la sortie des spokes à travers lui (S10). Coût horaire : à activer en fin de sprint."
  default     = false
}

variable "vm_size" {
  type        = string
  description = "Taille de la VM de test. Famille Dlsv6 : quota disponible en France Central (Basv2 à 0, B2s sans capacité). Exige le contrôleur NVMe."
  default     = "Standard_D2ls_v6"
}

variable "admin_username" {
  type        = string
  description = "Compte administrateur Linux de la VM de test."
  default     = "azureuser"
}

variable "ssh_public_key_path" {
  type        = string
  description = "Chemin de la clé publique SSH (jamais la clé privée). Générée par : ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519_lab"
  default     = "~/.ssh/id_ed25519_lab.pub"
}

variable "network_watcher_name" {
  type        = string
  description = "Network Watcher de la région, créé automatiquement par Azure (un seul par région et par abonnement)."
  default     = "NetworkWatcher_francecentral"
}

variable "network_watcher_resource_group" {
  type        = string
  description = "Groupe de ressources du Network Watcher."
  default     = "NetworkWatcherRG"
}

variable "log_analytics_workspace" {
  type = object({
    name                = string
    resource_group_name = string
  })
  description = "Workspace du socle (S02) qui reçoit les journaux du pare-feu."
  default = {
    name                = "law-lab-platform-frc"
    resource_group_name = "rg-lab-platform-frc"
  }
}
