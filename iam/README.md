# iam/

Rôles custom Azure du lab (S06). State : `iam.tfstate`.

Appliqué à la main, jamais par le pipeline (ADR-002). En PowerShell :

```powershell
# 1. Activer Owner sur sub-kestrel-lab via PIM (2 h), puis :
az login
$env:ARM_SUBSCRIPTION_ID = az account show --query id -o tsv
cd iam
terraform init
terraform plan -out tfplan
terraform apply tfplan
```

Droit requis pour créer une définition de rôle :
`Microsoft.Authorization/roleDefinitions/write` (Owner ou User Access Administrator).
