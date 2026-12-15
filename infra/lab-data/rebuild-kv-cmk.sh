#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# rebuild-kv-cmk.sh : sprint Données, séance 2 (Key Vault partie B)
# Remonte dans le BON ORDRE : coffre privé, clé avec rotation, identité de la CMK,
# rôle, exception "services approuvés", compte de stockage chiffré par la CMK.
#
# Prérequis :
#   - infra/lab-network déployé (VNet app et sous-réseau snet-lab-app-pe-frc)
#   - Owner actif via PIM, az login sur le tenant du lab
#   - Git Bash : MSYS_NO_PATHCONV=1 (sinon les ID /subscriptions/... sont cassés)
#
# Usage : ./rebuild-kv-cmk.sh 5678     (suffixe : nouveau nom de coffre, l'ancien
#                                       reste réservé 7 jours à cause de la purge protection)
# -----------------------------------------------------------------------------
set -euo pipefail
export MSYS_NO_PATHCONV=1

SUFFIX="${1:?Donne un suffixe de 4 chiffres, ex. ./rebuild-kv-cmk.sh 5678}"
LOC=francecentral
RG=rg-lab-data-frc
RG_NET=rg-lab-network-frc
VNET=vnet-lab-app-frc
SUBNET=snet-lab-app-pe-frc
KV=kv-lab-data-$SUFFIX
KEY=cmk-storage
MI=id-lab-cmk-storage
SA=stlabcmk$SUFFIX
ZONE=privatelink.vaultcore.azure.net
TTL=$(date -d "+1 day" +%Y-%m-%d 2>/dev/null || date -v+1d +%Y-%m-%d)
MYIP=$(curl -s https://ifconfig.me)

echo "== 1. Groupe de ressources"
az group create -n $RG -l $LOC --tags ttl=$TTL -o none

echo "== 2. Coffre : RBAC, purge protection, rétention 7 jours, accès limité à ton IP le temps du montage"
az keyvault create -n $KV -g $RG -l $LOC --sku standard \
  --enable-rbac-authorization true --enable-purge-protection true --retention-days 7 \
  --public-network-access Enabled --default-action Deny --bypass AzureServices \
  --tags ttl=$TTL -o none
az keyvault network-rule add -n $KV --ip-address $MYIP -o none
KV_ID=$(az keyvault show -n $KV --query id -o tsv)

echo "== 3. Te donner Key Vault Crypto Officer (gérer les clés)"
ME=$(az ad signed-in-user show --query id -o tsv)
az role assignment create --role "Key Vault Crypto Officer" \
  --assignee-object-id $ME --assignee-principal-type User --scope $KV_ID -o none

echo "== 4. Identité de la CMK + rôle sur le coffre (AVANT le compte de stockage)"
az identity create -n $MI -g $RG -l $LOC --tags ttl=$TTL -o none
MI_RID=$(az identity show -n $MI -g $RG --query id -o tsv)
MI_PID=$(az identity show -n $MI -g $RG --query principalId -o tsv)
az role assignment create --role "Key Vault Crypto Service Encryption User" \
  --assignee-object-id $MI_PID --assignee-principal-type ServicePrincipal --scope $KV_ID -o none

echo "== Attente de la propagation des rôles (3 minutes)"
sleep 180

echo "== 5. Clé RSA 3072 avec rotation automatique (90 jours, expiration 1 an)"
az keyvault key create --vault-name $KV -n $KEY --kty RSA --size 3072 -o none
cat > /tmp/rotation.json <<'JSON'
{ "lifetimeActions": [
    { "trigger": { "timeAfterCreate": "P90D" }, "action": { "type": "Rotate" } },
    { "trigger": { "timeBeforeExpiry": "P30D" }, "action": { "type": "Notify" } } ],
  "attributes": { "expiryTime": "P1Y" } }
JSON
az keyvault key rotation-policy update --vault-name $KV -n $KEY --value /tmp/rotation.json -o none

echo "== 6. Private endpoint du coffre + zone DNS privée"
az network private-endpoint create -n pe-kv-lab-data -g $RG -l $LOC \
  --vnet-name $VNET --subnet $SUBNET --subnet-resource-group $RG_NET \
  --private-connection-resource-id $KV_ID --group-id vault \
  --connection-name pec-kv-lab-data --tags ttl=$TTL -o none 2>/dev/null || \
az network private-endpoint create -n pe-kv-lab-data -g $RG -l $LOC \
  --subnet $(az network vnet subnet show -g $RG_NET --vnet-name $VNET -n $SUBNET --query id -o tsv) \
  --private-connection-resource-id $KV_ID --group-id vault \
  --connection-name pec-kv-lab-data --tags ttl=$TTL -o none
az network private-dns zone create -g $RG -n $ZONE -o none
az network private-dns link vnet create -g $RG -z $ZONE -n link-vnet-app \
  --virtual-network $(az network vnet show -g $RG_NET -n $VNET --query id -o tsv) \
  --registration-enabled false -o none
az network private-endpoint dns-zone-group create -g $RG --endpoint-name pe-kv-lab-data \
  -n default --private-dns-zone $ZONE --zone-name vault -o none

echo "== 7. Compte de stockage chiffré par la CMK (URI sans version = suit la rotation)"
az storage account create -n $SA -g $RG -l $LOC --sku Standard_LRS --kind StorageV2 \
  --https-only true --min-tls-version TLS1_2 --allow-blob-public-access false \
  --identity-type UserAssigned --user-identity-id $MI_RID \
  --encryption-key-source Microsoft.Keyvault \
  --encryption-key-vault https://$KV.vault.azure.net \
  --encryption-key-name $KEY --key-vault-user-identity-id $MI_RID \
  --tags ttl=$TTL -o none
SA_ID=$(az storage account show -n $SA -g $RG --query id -o tsv)
az role assignment create --role "Storage Blob Data Contributor" \
  --assignee-object-id $ME --assignee-principal-type User --scope $SA_ID -o none

echo "== 8. Vérifications"
az keyvault show -n $KV --query "{public:properties.publicNetworkAccess, bypass:properties.networkAcls.bypass, purge:properties.enablePurgeProtection}" -o table
az storage account show -n $SA -g $RG --query "encryption.{source:keySource, cle:keyVaultProperties.keyName, version:keyVaultProperties.currentVersionedKeyIdentifier}" -o table

cat <<MSG

Montage terminé. Ton IP ($MYIP) est encore autorisée sur le coffre, pour le test
de crypto-shredding. Suite (README) :
  - conteneur et fichier de test (attendre 2 min la propagation du rôle de données)
  - désactiver la clé, constater le refus, réactiver
  - refermer : az keyvault network-rule remove -n $KV --ip-address $MYIP
               az keyvault update -n $KV --public-network-access Disabled
MSG
