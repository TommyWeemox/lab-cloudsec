# Sprint 2 : Données (S11 partie cloud, S12, S04 partie B, S13)

- Durée cible : 3 sessions de 1 h 30 à 2 h, plus la clôture
- Code : `infra/lab-network` pour le réseau et la VM de test ; ressources de données
  créées dans le portail, dans `rg-lab-data-frc`, supprimé en fin de séance
- Domaines SC-500 : sécurité du stockage, Key Vault, bases de données, private endpoints

## Ordre de destruction (à chaque séance)
1. Supprimer `rg-lab-data-frc` (le private endpoint occupe `snet-lab-app-pe-frc`).
2. `terraform destroy` dans `infra/lab-network`.
3. `az group list -o table` : plus aucun groupe éphémère.

## Séance 1 : stockage sécurisé et private endpoint (faite le 3 décembre 2026)
Journal : `docs/sessions/S12.md`.

| Étape | Contenu |
|---|---|
| Identité | SAS par clé, SAS de délégation, rôle de données, clé partagée désactivée |
| Réseau | Pare-feu du service, private endpoint et zone DNS privée, accès public désactivé |
| State | Vérification de `stlabtfstate7242f4`, accès réseau public gardé (risque accepté) |

## Séance 2 : Key Vault partie B (S04 B) (faite le 4 décembre en CLI, rejouée en Terraform le 14)
| Durée | Étape |
|---|---|
| 10 min | Correction des exclusions d'accès conditionnel et nouvel export (si pas fait) |
| 10 min | `terraform apply` de lab-network ; coffre en modèle RBAC, purge protection |
| 25 min | Private endpoint du coffre (`privatelink.vaultcore.azure.net`), accès public coupé, test depuis la VM |
| 30 min | Clé gérée par le client (CMK) sur un compte de stockage : identité managée du compte, rôle Crypto Service Encryption User, rotation automatique |
| 15 min | Crypto-shredding : désactiver la clé, constater la perte d'accès aux données, réactiver |
| 10 min | Defender for Storage sur le compte de test : activation, réglages, alertes possibles, puis désactivation |

## Séance 3 : Azure SQL (S13, faite les 14 et 15 décembre 2026)
Journal : `docs/sessions/S13.md`. Infra : `infra/lab-data` (Terraform).

| Durée | Étape |
|---|---|
| 15 min | Serveur en authentification Entra seule, admin Entra par groupe |
| 20 min | TDE avec clé gérée par le service puis CMK depuis Key Vault |
| 20 min | Private endpoint SQL, accès public coupé, test depuis la VM |
| 20 min | Audit vers Log Analytics, requête KQL sur les connexions |
| 15 min | Defender for SQL : évaluation des vulnérabilités, alertes |

## Critères de réussite
- [x] SAS par clé refusé après désactivation de la clé partagée
- [x] SAS de délégation refusé sans rôle de données, accepté avec
- [x] Résolution DNS : IP publique depuis le PC, IP privée depuis la VM
- [x] Accès public désactivé : VM autorisée, PC refusé
- [x] Key Vault joignable uniquement par private endpoint (plus ton IP pour Terraform)
- [x] Compte de stockage chiffré par une CMK ; perte d'accès constatée sur SQL (Key access lost) quand la clé est désactivée
- [x] Azure SQL sans authentification SQL
- [ ] Audit SQL visible dans Log Analytics (configuré, aucun événement faute de client)

## Quiz de fin de sprint (objectif : 4 sur 5)
1. Quelle différence entre un SAS de compte, un SAS de service et un SAS de délégation
   d'utilisateur ? Lequel permet d'énumérer tout le compte s'il fuit ?
2. Un compte Owner peut-il lire un blob ? Pourquoi ?
3. Que filtre le pare-feu d'un compte de stockage, et que ne filtre-t-il pas ?
4. Expliquer le chemin DNS d'un nom `blob.core.windows.net` depuis un VNet lié à la zone
   privée, puis depuis Internet.
5. Que se passe-t-il pour les données chiffrées par une CMK si la clé est désactivée dans
   Key Vault ?
