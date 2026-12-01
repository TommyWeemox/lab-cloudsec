# ADR-003 : programme accéléré en sprints, Purview et sécurité de l'IA avancés

- Statut : accepté
- Date : 2026-12-01
- Séance : S06 (s'applique à toute la suite du programme)

## Contexte
Depuis l'ADR-002, le Terraform des labs est fourni : une séance prend environ 1 h 30 au
lieu de 3 h. La roadmap v3 restait calée sur 42 séances de 3 h, avec la sécurité de l'IA
en S25 et Purview en août 2027 (S33 à S35). Or ces deux sujets arrivent bien plus tôt
dans le poste SecOps, et la sécurité de l'IA pèse 20 à 25 % de la SC-500.

## Options envisagées
1. Garder la roadmap v3 et son rythme.
2. Avancer immédiatement Purview et la sécurité de l'IA, avant le bloc 2.
3. Garder le bloc 2 en premier, accélérer en sprints, puis enchaîner sécurité de l'IA et
   Purview avant le bloc 3.

## Décision
Option 3.
- Deux sessions d'environ 1 h 30 par semaine.
- Séances du cahier regroupées en sprints thématiques, chacun sous un seul déploiement
  Terraform (un dossier et un state par sprint).
- Préparation en amont par Claude (code, manipulations, questions), partie A resserrée à
  10 à 15 minutes par brique, clôture (journal, récap, PR) rédigée par Claude.
- Ordre : réseau, hybride, données, plateformes, conteneurs et gouvernance, jalon 1,
  sécurité de l'IA, Purview, posture et Sentinel, jalon 2, examen.
- Programme SC-500 couvert d'ici fin avril 2027. Examen au plus tard la semaine du
  14 juin 2027, avançable selon l'examen blanc 2.
- Le détail est dans la roadmap v4.

## Conséquences
- Purview et la sécurité de l'IA pratiqués dès février-mars 2027, au lieu d'août.
- Calendrier des essais gratuits recalé ; l'essai Microsoft 365 E5 couvre les trois
  séances Purview sans interruption.
- Le bloc 4 (détection, attaques, Python, XDR) est décalé après l'examen, sauf KQL et
  detection as code en parallèle léger.
- Moins de temps passé par notion : quiz de 5 questions à chaque fin de sprint, examen
  blanc à chaque jalon.

## Risques acceptés
- Compréhension plus superficielle. Mesure : un sprint dont le quiz est sous 4 sur 5 est
  repris avant de passer au suivant.
- Hausse du coût par session (ressources plus nombreuses). Mesure : destroy
  systématique, ressources coûteuses déployées en dernier et détruites en premier,
  alertes de budget inchangées.
