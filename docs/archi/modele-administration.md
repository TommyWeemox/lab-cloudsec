# Modèle d'administration du lab (S06 E5)

- Version : 1er décembre 2026
- Principe : aucun compte nominatif n'a de droit privilégié permanent, hors comptes d'urgence. Les droits privilégiés s'obtiennent par activation PIM, avec MFA et justification, pour une durée limitée.

## Qui peut activer quoi

| Rôle | Portée | Qui | Mode | Durée max | Exigences à l'activation |
|---|---|---|---|---|---|
| Administrateur général | Tenant | tom.admin | Éligible permanent | 2 h | MFA, justification |
| Administrateur de la sécurité | Tenant | tom.admin | Éligible permanent | 4 h | MFA, justification |
| Administrateur de groupes | Tenant | tom.admin | Éligible permanent | 2 h | MFA, justification |
| Owner | sub-kestrel-lab | tom.admin | Éligible permanent | 2 h | MFA, justification |
| Membre de GG-USB-Exception-RA (test) | Groupe | tom.admin | Éligible permanent | 2 h | MFA, justification |
| Administrateur général | Tenant | bg-01, bg-02 | Actif permanent | Sans objet | Passkey. Usage d'urgence uniquement |

## Droits permanents conservés

| Principal | Rôle | Portée | Justification |
|---|---|---|---|
| tom.admin | Storage Blob Data Contributor | Compte de state | Lancer Terraform en local (ADR-002). Rôle de données ciblé |
| tom.admin | Management Group Contributor | Hérité de la racine | Gestion des groupes d'administration. Non privilégié |
| GG-VM-Operators | Lab VM Operator (custom) | sub-kestrel-lab | Opérateurs VM : lire, démarrer, arrêter, redémarrer. Ni suppression ni modification |
| id-lab-github-oidc | Contributor, Blob Data Contributor | Abonnement, state | Pipeline d'apply (S03), fédération limitée à l'environnement lab-apply |
| id-lab-github-oidc-plan | Reader, Blob Data Contributor | Abonnement, state | Pipeline de plan (S03), fédération limitée aux pull requests |
| MTP Unified RBAC | User Access Administrator | Workspace Sentinel | Application Microsoft (portail Defender) |

## Rôles custom

| Rôle | Type | Permissions | Attribué à |
|---|---|---|---|
| Lab VM Operator | Azure | Lecture des VM et des groupes de ressources, start, powerOff, deallocate, restart | GG-VM-Operators |
| Lab App Credential Reader | Entra | `microsoft.directory/applications/allProperties/read` | Personne (modèle prêt pour un auditeur) |

Lab VM Operator est géré dans la racine Terraform `iam/` (state `iam.tfstate`), appliquée à la main après activation PIM d'Owner. Le pipeline ne peut pas créer de définitions de rôles.

## Preuves

| Contrôle | Où |
|---|---|
| Activations et attributions PIM | PIM > Audit des ressources, journaux d'audit Entra (RoleManagement) |
| Attributions Azure temporaires | Journal d'activité : `roleAssignments/write` par MS-PIM |
| Revues d'accès | Identity governance > Révisions d'accès > Résultats |
| Droits privilégiés en place | `docs/exports/S06-E4-audit-droits.md` |

## Contrôles et limites

- PIM interdit de modifier sa propre attribution : les changements sur tom.admin passent par bg-01.
- PIM ne bloque pas les attributions directes. Détection à mettre en place (S23-S24) : `roleAssignments/write` et ajout à un groupe protégé dont l'auteur n'est pas le service PIM.
- Les journaux d'audit Entra ne sont pas encore envoyés vers le workspace (rétention portail : 30 jours).
- Écart ouvert : le compte Tom ROMAN, créateur du tenant, est Owner actif permanent de l'abonnement. À passer en éligible.
- Amélioration possible : remplacer l'éligibilité Administrateur général de tom.admin par des rôles plus restreints pour le travail courant, et attribuer les éligibilités à des groupes plutôt qu'à des utilisateurs.
