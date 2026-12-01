# infra/

Une racine Terraform = un dossier avec son propre backend (un fichier de state par dossier).

| Dossier | State | Contenu | Cycle de vie |
|---|---|---|---|
| platform/ | platform.tfstate | Groupe de ressources, Log Analytics, budget de l'abonnement (S02) | Permanent |
| lab-network/ | lab-network.tfstate | Hub-and-spoke, NSG, ASG, Bastion, VM de test, flow logs, pare-feu (S07, S10) | Apply et destroy à chaque session |

Fichiers d'une racine :

    versions.tf    (versions + backend)   providers.tf    variables.tf
    locals.tf      main.tf                budget.tf       outputs.tf
    terraform.tfvars (valeurs non sensibles)   .terraform.lock.hcl (commite)
