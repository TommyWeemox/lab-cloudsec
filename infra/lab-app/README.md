# infra/lab-app : Juice Shop derrière un Application Gateway WAF v2 (S14)

Racine Terraform éphémère, state `lab-app.tfstate`. Elle dépend de `infra/lab-network`.

```
Internet ──HTTP:80──> pip-agw-lab-waf ──> agw-lab-waf (WAF_v2, Prevention)
                                              │ trafic privé
                                       aci-lab-juice (IP privée, port 3000)
```

## Cycle d'une séance

```bash
export MSYS_NO_PATHCONV=1
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
cd infra/lab-app
terraform init
terraform apply            # environ 10 à 15 minutes (App Gateway)
terraform output waf_public_ip

# Fin de séance : lab-app AVANT lab-network
terraform destroy
```

## Ce que la racine déploie

| Fichier | Contenu |
|---|---|
| `network.tf` | Subnets d'intégration App Service (délégué Microsoft.Web), ACI (délégué) et App Gateway (dédié, service endpoint Microsoft.Web) |
| `aci.tf` | Juice Shop en Azure Container Instances, IP privée uniquement |
| `waf.tf` | IP publique, policy WAF en Prevention (DRS 2.1 et Bot Manager 1.1), App Gateway WAF_v2, logs vers `law-lab-platform-frc` en tables dédiées |

## Tests

```bash
IP=$(terraform output -raw waf_public_ip)
curl -s -o /dev/null -w "%{http_code}\n" "http://$IP/rest/products/search?q=apple"                 # 200
curl -s -o /dev/null -w "%{http_code}\n" "http://$IP/rest/products/search?q=apple'))%20OR%201=1--" # 403
```

```kql
AGWFirewallLogs
| where TimeGenerated > ago(1h)
| project TimeGenerated, ClientIp, RequestUri, RuleId, Message, Action
```

## Notes
- Le portail proposait DRS 2.2 ; la racine fixe 2.1, version stable côté provider.
- L'App Service (quota à 0 en France Central) n'est pas déployé : seul son subnet
  d'intégration est prêt.
