# S06 E4 : audit des droits privilégiés

- Date : 1er décembre 2026
- Portée : abonnement `sub-kestrel-lab`, attributions héritées comprises (groupes d'administration, racine)
- Rôles audités : Owner, Contributor, User Access Administrator
- Commande :

```powershell
az role assignment list --all --include-inherited `
  --query "[?roleDefinitionName=='Owner' || roleDefinitionName=='Contributor' || roleDefinitionName=='User Access Administrator'].{role:roleDefinitionName, principal:principalName, type:principalType, scope:scope}" `
  -o table
```

L'ID d'abonnement est remplacé par `<sub>` (dépôt public).

## Attributions actives

| # | Principal | Type | Rôle | Portée | Verdict |
|---|---|---|---|---|---|
| 1 | Tom ROMAN (compte invité créateur du tenant) | Utilisateur | Owner | `/subscriptions/<sub>` | Écart : utilisateur nominatif en actif permanent |
| 2 | id-lab-github-oidc | Identité managée | Contributor | `/subscriptions/<sub>` | Conforme : identité de déploiement du pipeline (S03) |
| 3 | MTP Unified RBAC | Service principal Microsoft | User Access Administrator | Workspace `law-lab-platform-frc` | Conforme : application Microsoft créée par le rattachement de Sentinel au portail Defender. Ne pas modifier |
| 4 | MTP Unified RBAC | Service principal Microsoft | User Access Administrator | Solution `SecurityInsights(law-lab-platform-frc)` | Conforme : idem |
| 5 | tom.admin | Utilisateur | Owner | `/subscriptions/<sub>` | Conforme : activation PIM temporaire (2 h) en cours au moment de l'audit |

## Attributions éligibles (PIM)

| Principal | Rôle | Portée | Activation |
|---|---|---|---|
| tom.admin | Owner | `/subscriptions/<sub>` | 2 h, MFA, justification |

## Corrections déjà faites (24/11/2026)

Trois attributions Owner actives permanentes de tom.admin supprimées : une directe sur l'abonnement et deux héritées de groupes d'administration. Remplacées par une éligibilité PIM.

## Écarts restants

| Écart | Risque | Action |
|---|---|---|
| Tom ROMAN Owner actif permanent | Un compte personnel externe, hors PIM, détient tous les droits sur l'abonnement | Passer en éligible via PIM après le passage de l'abonnement en paiement à l'utilisation |
| Éligibilités attribuées à des utilisateurs et non à des groupes | Gestion moins lisible si le nombre d'administrateurs augmente | Acceptable pour un lab à un administrateur. En entreprise : groupe d'administration éligible |

## Points de vigilance

- Les identités de charge de travail (pipeline, services Microsoft) gardent des droits permanents : PIM vise les humains. Elles se protègent par la fédération restreinte, le rôle au plus juste et la surveillance.
- Un User Access Administrator inconnu doit toujours être identifié : ici, application Microsoft légitime (éditeur `f8cdef31-a31e-4b4a-93e4-5f571e91255a`, tenant de services Microsoft).
