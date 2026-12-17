# infra/

Une racine Terraform = un dossier avec son propre backend (un fichier de state par dossier).

| Dossier | State | Contenu | Cycle de vie |
|---|---|---|---|
| platform/ | platform.tfstate | Groupe de ressources, Log Analytics, budget de l'abonnement (S02) | Permanent |
| lab-network/ | lab-network.tfstate | Hub-and-spoke, NSG, ASG, Bastion, VM de test, flow logs, pare-feu (S07, S10) | Apply et destroy à chaque session |
| lab-data/ | lab-data.tfstate | Key Vault, CMK, stockage chiffré, Azure SQL durci, Defender for SQL (S04 B, S13) | Apply et destroy à chaque session, avant lab-network |
| lab-app/ | lab-app.tfstate | Subnets dédiés, Juice Shop en ACI, Application Gateway WAF v2, logs WAF (S14) | Apply et destroy à chaque session, avant lab-network |

Fichiers d'une racine :

    versions.tf    (versions + backend)   providers.tf    variables.tf
    locals.tf      main.tf                budget.tf       outputs.tf
    terraform.tfvars (valeurs non sensibles)   .terraform.lock.hcl (commite)

Ordre de destruction en fin de session : `lab-app` et `lab-data` d'abord (ils occupent des
subnets du VNet app), puis `lab-network`. Ne jamais supprimer à la main un groupe géré par
Terraform.
