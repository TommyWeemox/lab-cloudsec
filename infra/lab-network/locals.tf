# -----------------------------------------------------------------------------
# locals.tf
# -----------------------------------------------------------------------------

locals {
  location_short = {
    francecentral = "frc"
    westeurope    = "weu"
    northeurope   = "neu"
    swedencentral = "sec"
  }[var.location]

  # Tout ce dossier est détruit en fin de session (ADR-002) : lifecycle = ephemeral.
  tags = {
    owner       = "tom"
    project     = "lab-cloudsec"
    bloc        = var.bloc
    cost-center = "lab"
    lifecycle   = "ephemeral"
    data-class  = "internal"
  }

  # Plan d'adressage du cahier S07 (E1, E2). Aucun chevauchement avec l'on-prem
  # 192.168.50.0/23, pour le VPN du sprint hybride.
  vnets = {
    hub  = { cidr = "10.10.0.0/22" }
    app  = { cidr = "10.20.0.0/22" }
    data = { cidr = "10.30.0.0/22" }
  }

  # Adresse fixe de la VM de test : les commandes Network Watcher du README l'utilisent.
  vm_private_ip = "10.20.0.4"

  # Adresse de la plateforme Azure par laquelle arrive Bastion Developer.
  bastion_developer_source = "168.63.129.16"
}
