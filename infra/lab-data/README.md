# infra/lab-data : sprint Données (Key Vault, CMK, Azure SQL)

Racine Terraform éphémère, state `lab-data.tfstate`. Elle dépend de `infra/lab-network`.

## Cycle d'une séance

```bash
export MSYS_NO_PATHCONV=1
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)

# 1. Réseau
cd infra/lab-network && terraform apply

# 2. Données (environ 10 minutes, dont 2 minutes d'attente pour les rôles)
cd ../lab-data
terraform init
terraform apply -var="my_ip=$(curl -4 -s https://ifconfig.me)"

# 3. Fin de séance : données AVANT réseau
terraform destroy -var="my_ip=$(curl -4 -s https://ifconfig.me)"
cd ../lab-network && terraform destroy
```

## Ce que la racine déploie

| Fichier | Contenu |
|---|---|
| `keyvault.tf` | Coffre RBAC, purge protection, rétention 7 jours, pare-feu (ton IP + services approuvés), clé `cmk-data` RSA 3072 avec rotation à 90 jours, identité `id-lab-cmk-data` avec Crypto Service Encryption User, private endpoint et zone `privatelink.vaultcore.azure.net` |
| `storage.tf` | Compte de stockage sans clé partagée, chiffré par la CMK (clé sans version) |
| `sql.tf` | Serveur SQL en authentification Entra uniquement, TDE en CMK avec rotation automatique, accès public refusé, base Basic, audit vers `law-lab-platform-frc`, Defender for SQL (alertes), private endpoint et zone `privatelink.database.windows.net` |

Le suffixe des noms est aléatoire et change à chaque cycle : un coffre avec purge
protection reste réservé 7 jours après suppression.

## Leçons intégrées (4 décembre 2026)

1. Rôle de l'identité attribué **sur le coffre**, puis attente de propagation (`time_sleep`).
2. `bypass = "AzureServices"` : sans lui, le stockage et SQL sont refusés
   (`KeyVaultAuthenticationFailure`).
3. Clé sans version (stockage) ou `auto_rotation_enabled` (SQL) pour suivre la rotation.
4. Git Bash : `MSYS_NO_PATHCONV=1`.
5. Destroy de `lab-data` avant `lab-network`.

## Leçons intégrées (14 et 15 décembre 2026)

6. Ne jamais supprimer à la main (`az group delete`) un groupe géré par Terraform :
   le state ne correspond plus à la réalité. Toujours `terraform destroy`.
7. Après un destroy, le coffre reste réservé 7 jours : relancer avec
   `terraform apply -replace=random_string.suffix ...` pour tirer un nouveau suffixe.
8. `lifecycle { ignore_changes = [transparent_data_encryption_key_vault_key_id] }`
   sur le serveur SQL : la clé TDE est portée par la ressource dédiée.
9. Crypto-shredding testé : clé désactivée, base inaccessible en moins de 15 minutes ;
   au-delà de 30 minutes, réactiver la clé puis faire **Revalidate key** dans le TDE.

`rebuild-kv-cmk.sh` reste disponible comme alternative en CLI.
