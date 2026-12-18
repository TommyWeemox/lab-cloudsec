# Sprint 3 : Plateformes (App Service, WAF, Functions, API Management, Logic Apps)

- Durée cible : 3 sessions, plus la clôture
- Code : `infra/lab-app` (WAF et Juice Shop) ; Functions, APIM et Logic Apps créés dans le
  portail ou en CLI, dans des groupes éphémères supprimés en fin de séance
- Domaines SC-500 : protection des applications (domaine 2), calcul serverless et
  conteneurs (domaine 3), journalisation (domaine 4)
- Avance sur la roadmap v4.1, qui plaçait ce sprint en janvier

## Séance 0 : Azure Functions sans secret (faite le 15 décembre, dans S13)
Function App Flex Consumption, identité managée, rôle Storage Blob Data Owner, stockage
de l'hôte en `AzureWebJobsStorage__accountName`. Journal : `docs/sessions/S13.md`.

## Séance 1 : Juice Shop derrière un WAF (faite le 16 décembre 2026)
Journal : `docs/sessions/S14.md`. Infra : `infra/lab-app`.

| Étape | Contenu |
|---|---|
| Réseau | Subnets dédiés App Gateway, ACI et intégration App Service |
| Appli | Juice Shop en ACI, IP privée uniquement |
| WAF | App Gateway WAF_v2, policy en Prevention (DRS et Bot Manager), custom rule IPMatch |
| Logs | Diagnostic settings en tables dédiées, KQL sur `AGWFirewallLogs` |

## Séance 2 : API Management et Logic Apps (faite le 18 décembre 2026)
Journal : `docs/sessions/S15.md`. Logic App vue en théorie, workflow reporté au sprint Sentinel.

| Durée | Étape |
|---|---|
| 10 min | APIM en tier Consumption |
| 20 min | API simple, appel avec subscription key |
| 20 min | Policy validate-jwt (jeton Entra), puis rate-limit (429) |
| 30 min | Logic App avec identité managée et rôle Reader, appel ARM sans secret |

## Séance 3 : clôture
Accès conditionnel (avant le 21 décembre), QCM de fin de sprint, récap, merges.

## Critères de réussite
- [x] Function sans connection string ni clé de stockage
- [x] Backend sans IP publique, joignable uniquement par le WAF
- [x] Injection SQL et XSS bloquées (403), trafic légitime accepté (200)
- [x] Décisions du WAF visibles en KQL
- [ ] App Service : identité managée, Key Vault reference, Easy Auth, access restrictions
      (bloqué par le quota, demande à faire)
- [x] API protégée par jeton Entra et limitation de débit
- [ ] Automatisation par Logic App sans secret (reportée au sprint Sentinel)

## Quiz de fin de sprint (objectif : 4 sur 5)
1. Pourquoi une App Gateway en Standard_v2 ne protège-t-elle pas l'appli ?
2. Différence entre VNet integration et private endpoint pour une App Service ?
3. Comment une Function s'authentifie-t-elle à son stockage d'hôte sans secret ?
4. Où bloquer une IP malveillante qui attaque une appli web publiée, et pourquoi pas dans
   une règle réseau du firewall derrière un DNAT ?
5. Comment protéger une API exposée par APIM avec Entra ID ?
