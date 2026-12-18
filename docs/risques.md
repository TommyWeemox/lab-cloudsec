# Registre de risques

| Risque | Impact | Probabilité | Mesure | Statut |
|---|---|---|---|---|
| Dépassement du budget (VM, firewall oublié) | Moyen | Moyenne | Alertes 50/75/100 %, ressources ephemeral détruites chaque nuit | Actif |
| Perte d'accès au tenant | Élevé | Faible | Deux comptes brise-glace testés ; clés FIDO2 physiques à ajouter | Partiel |
| Fuite de secret dans le dépôt public | Élevé | Faible | gitleaks en pre-commit, secret scanning et push protection | Actif |
| Droits trop larges à la racine | Élevé | Faible | Accès élevé et Propriétaire temporaires retirés ; PIM et rôle personnalisé en S06 | En cours |
| Fin de l'essai Azure (crédit de 30 jours) | Moyen | Certaine | Noter la date, passer en paiement à l'usage avant S02 | À faire |
| Compte de state joignable depuis Internet (accès réseau public ouvert) | Élevé | Faible | Clé partagée désactivée (Entra seul), versioning, soft delete, verrou ; private endpoint au sprint hybride (VPN) | Accepté |
| Compte admin `tom.admin` exclu de toutes les stratégies d'accès conditionnel | Élevé | Moyenne | Stratégies en rapport seul ; retirer l'exclusion et n'exclure que le groupe brise-glace avant le 21/12 | À faire |
| Désactivation ou suppression de la CMK (panne totale des données, équivalent ransomware) | Élevé | Faible | Purge protection, RBAC restreint sur les clés, alerte sur KeyUpdate et KeyDelete à créer | Partiel |
| Exclusions d'accès conditionnel incohérentes dans le lab (tom.admin exclu, CA03 en MFA simple) | Moyen | Faible | Stratégies en report-only, aucun effet appliqué ; à corriger si elles sont activées | Accepté |
