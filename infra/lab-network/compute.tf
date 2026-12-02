# -----------------------------------------------------------------------------
# compute.tf : VM de test et Azure Bastion Developer (S07 E6, E7)
# -----------------------------------------------------------------------------
# Tout ce fichier dépend de var.enable_compute (count = 0 ou 1).

resource "azurerm_network_interface" "test" {
  count = var.enable_compute ? 1 : 0

  name                = "nic-${var.project}-test-${local.location_short}"
  location            = azurerm_resource_group.compute.location
  resource_group_name = azurerm_resource_group.compute.name
  tags                = local.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.workload["app-workload"].id
    private_ip_address_allocation = "Static"
    private_ip_address            = local.vm_private_ip
    # Aucune IP publique : la VM n'est joignable que par Bastion.
  }
}

# La carte réseau rejoint l'ASG d'administration : c'est ce qui lui ouvre SSH.
# Retirer cette association coupe l'accès Bastion (critère de réussite du cahier).
resource "azurerm_network_interface_application_security_group_association" "test_admin" {
  count = var.enable_compute ? 1 : 0

  network_interface_id          = azurerm_network_interface.test[0].id
  application_security_group_id = azurerm_application_security_group.admin.id
}

resource "azurerm_linux_virtual_machine" "test" {
  count = var.enable_compute ? 1 : 0

  name                  = "vm-${var.project}-test-${local.location_short}"
  location              = azurerm_resource_group.compute.location
  resource_group_name   = azurerm_resource_group.compute.name
  size                  = var.vm_size
  network_interface_ids = [azurerm_network_interface.test[0].id]
  admin_username        = var.admin_username

  # Les tailles v6 n'acceptent que le contrôleur de disque NVMe.
  disk_controller_type = "NVMe"

  # Authentification par clé uniquement : aucun mot de passe n'existe.
  disable_password_authentication = true
  admin_ssh_key {
    username   = var.admin_username
    public_key = file(pathexpand(var.ssh_public_key_path))
  }

  # POINT DE LECTURE 3 : Trusted Launch. Secure Boot refuse un chargeur de
  # démarrage non signé (bootkit), le vTPM permet l'attestation de l'intégrité du
  # démarrage. Exige une image de génération 2.
  secure_boot_enabled = true
  vtpm_enabled        = true

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  tags = local.tags
}

# Arrêt automatique à 23 h : filet de sécurité si le destroy est oublié.
resource "azurerm_dev_test_global_vm_shutdown_schedule" "test" {
  count = var.enable_compute ? 1 : 0

  virtual_machine_id    = azurerm_linux_virtual_machine.test[0].id
  location              = azurerm_resource_group.compute.location
  enabled               = true
  daily_recurrence_time = "2300"
  timezone              = "Romance Standard Time"

  notification_settings {
    enabled = false
  }

  tags = local.tags
}

# Bastion Developer : gratuit, sans IP publique ni sous-réseau dédié.
# Limite (piège du cahier) : il ne joint que les VM de SON réseau. Il est donc
# placé dans le spoke app, à côté de la VM, et non dans le hub.
resource "azurerm_bastion_host" "dev" {
  count = var.enable_compute ? 1 : 0

  name                = "bas-${var.project}-app-${local.location_short}"
  location            = azurerm_resource_group.network.location
  resource_group_name = azurerm_resource_group.network.name
  sku                 = "Developer"
  virtual_network_id  = azurerm_virtual_network.this["app"].id
  tags                = local.tags
}
