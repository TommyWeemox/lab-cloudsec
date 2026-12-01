# infra/lab-network : sprint Réseau (S07 et S10)

State : `lab-network.tfstate`. Tout est détruit en fin de session (ADR-002).

## Ce que crée ce dossier

| Brique | Détail | Séance |
|---|---|---|
| 3 réseaux | hub 10.10.0.0/22, app 10.20.0.0/22, data 10.30.0.0/22 | S07 E1 |
| Sous-réseaux | Hub : GatewaySubnet, AzureFirewallSubnet, AzureFirewallManagementSubnet, shared. Spokes : workload et pe | S07 E2 |
| Sortie implicite coupée | `default_outbound_access_enabled = false` | S07 E3 |
| Peerings | Hub vers chaque spoke, dans les deux sens. Pas de peering entre spokes | S07 E4 |
| NSG et ASG | Un NSG par sous-réseau de charges, refus explicite en 4000, SSH seulement depuis Bastion vers l'ASG admin | S07 E5 |
| VM de test | Ubuntu 24.04, sans IP publique, Trusted Launch, clé SSH, arrêt à 23 h (`enable_compute`) | S07 E6 |
| Bastion Developer | Gratuit, dans le spoke app (`enable_compute`) | S07 E7 |
| Flow logs | VNet flow logs des 3 réseaux, rétention 7 jours | S07 E8 |
| Pare-feu | Azure Firewall Basic, sortie limitée aux dépôts Ubuntu et Microsoft, journaux vers Log Analytics (`enable_firewall`) | S10 |

## Prérequis (une fois)

```powershell
# 1. Clé SSH dédiée au lab (la clé privée ne quitte jamais le poste)
ssh-keygen -t ed25519 -f $HOME\.ssh\id_ed25519_lab

# 2. Network Watcher de la région : vérifier qu'il existe
az network watcher list -o table
# S'il n'y en a pas pour francecentral :
az network watcher configure -g NetworkWatcherRG -l francecentral --enabled true

# 3. Taille de VM disponible pour l'abonnement (sinon changer vm_size dans terraform.tfvars)
az vm list-skus -l francecentral --size Standard_B --query "[?length(restrictions)==``0``].name" -o tsv
```

## Déroulé

```powershell
# Activer Owner via PIM, puis :
az login
$env:ARM_SUBSCRIPTION_ID = az account show --query id -o tsv
cd infra/lab-network
terraform init
terraform plan -out tfplan      # relire le plan
terraform apply tfplan
```

### Preuves S07 (E9), pare-feu désactivé

```powershell
$rg = "rg-lab-compute-frc"; $vm = "vm-lab-test-frc"

# SSH depuis Bastion : Allow attendu
az network watcher test-ip-flow -g $rg --vm $vm --direction Inbound --protocol TCP --local 10.20.0.4:22 --remote 168.63.129.16:50000

# SSH depuis le spoke data : Deny attendu
az network watcher test-ip-flow -g $rg --vm $vm --direction Inbound --protocol TCP --local 10.20.0.4:22 --remote 10.30.0.4:50000

# Chemin vers le spoke data : aucun (None) attendu
az network watcher show-next-hop -g $rg --vm $vm --source-ip 10.20.0.4 --dest-ip 10.30.0.4

# Depuis la VM (connexion Bastion) : échec attendu, aucune sortie Internet
curl -m 5 https://example.com
```

### S10 : activer le pare-feu

Passer `enable_firewall = true` dans terraform.tfvars, puis plan et apply (environ 10 minutes de déploiement).

```bash
# Depuis la VM (connexion Bastion)
curl -m 5 -I https://ubuntu.com        # autorisé par la règle d'application
curl -m 5 -I https://example.com       # refusé
```

Dans Log Analytics : `AZFWApplicationRule | sort by TimeGenerated desc | take 20`.

### Fin de session

```powershell
terraform destroy
az group list --query "[?tags.lifecycle=='ephemeral'].name" -o tsv   # doit être vide
```

## Coût indicatif

Réseaux, NSG, ASG et Bastion Developer : gratuits. VM B2ats_v2 : quelques centimes de l'heure. Azure Firewall Basic : environ 0,40 € de l'heure plus deux IP publiques. Une session complète : environ 1 €.
