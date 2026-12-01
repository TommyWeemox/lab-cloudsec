# Sprint 1 : Réseau Azure (S07 et S10)

- Durée cible : 1 à 2 sessions de 1 h 30
- Code : `infra/lab-network` (Terraform fourni, ADR-002)
- Domaines SC-500 : D2 (NSG, ASG, pare-feu, Network Watcher), D3 (Bastion, Trusted Launch)

## Avant la session (10 min, une fois)

- [ ] Clé SSH : `ssh-keygen -t ed25519 -f $HOME\.ssh\id_ed25519_lab`
- [ ] Network Watcher présent en France Central (`az network watcher list -o table`)
- [ ] Une taille B disponible dans la région (commande dans le README du dossier)
- [ ] Branche `s07-reseau` créée depuis main à jour

## Session 1 : S07

| Durée | Étape |
|---|---|
| 5 min | Activer Owner via PIM, `az login`, `ARM_SUBSCRIPTION_ID` |
| 10 min | `terraform init` et `plan` : lire le plan, repérer les 3 points de lecture dans le code |
| 10 min | `terraform apply` (environ 5 minutes), pendant ce temps : partie A ci-dessous |
| 15 min | Partie A dans le portail, sur les ressources déployées |
| 20 min | Preuves E9 avec Network Watcher, connexion Bastion, test de sortie Internet |
| 10 min | Test Lab VM Operator avec pilote01 (démarrer : oui, supprimer : non) |
| 10 min | Quiz, puis `terraform destroy` si S10 est faite une autre fois |

### Partie A : ce qu'il faut regarder dans le portail

1. **NSG nsg-lab-app-workload-frc > Règles de sécurité de trafic entrant** : lire les trois règles par défaut (65000 AllowVnetInBound, 65001 AllowAzureLoadBalancerInBound, 65500 DenyAllInBound). Question : que laisserait passer 65000 sans notre règle 4000 ?
2. **Même NSG > règle 100** : la destination est un ASG, pas une adresse. Comprendre pourquoi c'est plus robuste.
3. **Carte réseau de la VM > Règles de sécurité effectives** : la vue que l'examen appelle « effective security rules ».
4. **Sous-réseau snet-lab-app-workload-frc** : repérer l'option « sous-réseau privé » (sortie par défaut désactivée).
5. **Réseau vnet-lab-app-frc > Peerings** : un seul peering, vers le hub. Pourquoi app ne voit-il pas data ?
6. **VM > Configuration de sécurité** : Trusted Launch, Secure Boot et vTPM activés.
7. **Network Watcher > Topologie** (ou Insights réseau) : la carte du hub-and-spoke.
8. **Retirer la carte réseau de l'ASG** dans le portail, tenter Bastion (échec), puis `terraform plan` : Terraform détecte la dérive et la corrige à l'apply.

## Session 2 : S10 (pare-feu)

| Durée | Étape |
|---|---|
| 5 min | `enable_firewall = true`, plan, apply (environ 10 minutes) |
| 15 min | Partie A : stratégie de pare-feu, collection de règles d'application, table de routage des spokes |
| 15 min | Depuis la VM : ubuntu.com autorisé, example.com refusé. Requête KQL sur AZFWApplicationRule |
| 10 min | `show-next-hop` vers 10.30.0.4 : VirtualAppliance, comparer avec la session 1 |
| 10 min | Quiz, `terraform destroy`, vérification qu'aucun groupe éphémère ne reste |

## Critères de réussite

- [ ] SSH depuis Bastion : Allow (test-ip-flow)
- [ ] SSH depuis le spoke data : Deny
- [ ] Aucune route entre spokes (pare-feu désactivé)
- [ ] La VM ne sort pas sur Internet sans pare-feu
- [ ] Retirer l'ASG coupe Bastion, l'apply le remet
- [ ] Des flow logs arrivent dans le conteneur `insights-logs-flowlogflowevent`
- [ ] Avec le pare-feu : ubuntu.com autorisé, example.com refusé, visibles dans AZFWApplicationRule
- [ ] pilote01 démarre la VM mais ne peut pas la supprimer (Lab VM Operator, report de S06)

## Quiz de fin de sprint (objectif : 4 sur 5)

1. Une VM sans IP publique dans un sous-réseau standard peut-elle sortir sur Internet ? Que change `default_outbound_access_enabled = false` ?
2. Pourquoi la règle par défaut AllowVnetInBound est-elle dangereuse dans un hub-and-spoke ?
3. Différence entre une règle NSG qui vise une adresse et une règle qui vise un ASG ?
4. Le peering est-il transitif ? Comment deux spokes pourraient-ils communiquer, et pourquoi ne le veut-on pas ici ?
5. Pourquoi Bastion Developer est-il placé dans le spoke app plutôt que dans le hub ?
