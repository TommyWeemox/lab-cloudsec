# -----------------------------------------------------------------------------
# variables.tf
# -----------------------------------------------------------------------------

variable "my_ip" {
  type        = string
  description = "Ton IP publique, autorisée sur le pare-feu du coffre pour que Terraform crée la clé. Passée à l'apply : -var=\"my_ip=$(curl -4 -s https://ifconfig.me)\""
}

variable "sql_admin_upn" {
  type        = string
  description = "UPN du compte Entra administrateur du serveur SQL (en prod : un groupe)."
  default     = "tom.admin@tomlab1outlook.onmicrosoft.com"
}

variable "location" {
  type    = string
  default = "francecentral"
}
