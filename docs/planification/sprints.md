# Plan des sprints et suivi

[Tableau interactif](tableau.html) · [Fiches et estimations](backlog.csv) · [Critères d’acceptation](specifications.md)

## Comment lire ce plan

Le calendrier pédagogique fixe les semaines **S5** et **S6**. S1 à S4 reconstituent une progression plausible, sans attribuer de dates de réalisation à des personnes. L’historique Git débute le [13 décembre 2026](https://github.com/imranelak1/dar-zaafrane/commit/eec401e). L’ajout du [serveur](https://github.com/imranelak1/dar-zaafrane/commit/258dc2d) et le [branchement du client](https://github.com/imranelak1/dar-zaafrane/commit/7cc01e6) datent du 19 décembre. Les estimations sont des points de complexité établis à partir du périmètre connu.

Le tableau mesure les éléments disponibles aujourd’hui pour chaque lot. Une fiche affectée à S6 peut avoir été livrée après cette semaine. Les valeurs ne mesurent donc ni une vélocité historique ni des heures travaillées.

<!-- suivi -->
| Sprint | Fiches | Points livrés / prévus | À faire | En cours | À valider | Livré | Bloqué |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| **S1** | 2 | 0 / 8 | 0 | 0 | 2 | 0 | 0 |
| **S2** | 2 | 8 / 8 | 0 | 0 | 0 | 2 | 0 |
| **S3** | 2 | 13 / 13 | 0 | 0 | 0 | 2 | 0 |
| **S4** | 4 | 23 / 23 | 0 | 0 | 0 | 4 | 0 |
| **S5** | 4 | 14 / 14 | 0 | 0 | 0 | 4 | 0 |
| **S6** | 2 | 8 / 8 | 0 | 0 | 0 | 2 | 0 |
| **S7** | 2 | 13 / 13 | 0 | 0 | 0 | 2 | 0 |
| **S8** | 6 | 8 / 25 | 0 | 0 | 4 | 2 | 0 |
| **S9** | 1 | 0 / 5 | 1 | 0 | 0 | 0 | 0 |
| **Ensemble** | 25 | 87 / 117 | 1 | 0 | 6 | 18 | 0 |
<!-- fin suivi -->

## Objectif et preuve attendue par sprint

| Sprint | Fenêtre de référence | Objectif | Critère de sortie et suivi |
| --- | --- | --- | --- |
| S1 | Cadrage proposé | Fixer les rôles et les parcours | Relire la [spécification](specifications.md) de la commande à 205 DH avec les maquettes. Faire confirmer les accès de l’équipe au fichier Figma. |
| S2 | Conception proposée | Préparer le catalogue et les itinéraires | Vérifier sept restaurants et leurs 42 associations avec les quartiers. Ouvrir la carte et la fiche d’un plat. |
| S3 | Prototype proposé | Passer une commande en local | Démontrer un panier d’une seule enseigne, un refus de code et le suivi jusqu’à la remise. |
| S4 | Version 1 prévue avant S5 | Terminer le flux client, restaurateur et livreur | Vérifier les formulaires et les rôles, la gestion du menu, le refus d’une offre et le retrait. Rejouer les [tests d’interface](../../test/demo_scenario_test.dart). |
| S5 | 30 nov. au 6 déc. 2026 | Version 2 avec recherche, avis, promotions et vue de la flotte | Tester le filtre par ingrédient, suivre une vague et vérifier les compteurs. Le graphique Flutter demandé au programme reste dans US-13. |
| S6 | 7 au 13 déc. 2026 | Finaliser l’ergonomie et les livrables | Vérifier le mode sombre, la tablette, les données de démonstration, le guide et l’installation. Le [test sur émulateur](https://github.com/imranelak1/dar-zaafrane/actions/runs/50467393605) documente l’APK connecté le 19 décembre. |
| S7 | Extension du 19 déc. 2026 | Partager les commandes entre appareils | Rejouer la [commande à quatre rôles](../../test/connected.dart). Les [résultats joints au rapport](../rapport/annexes/tests.txt) couvrent la version 1.0.0. |
| S8 | Lot DevOps en validation | Construire, tester, publier et déployer une version traçable | Conserver les liens de CI et de revue, l’empreinte de l’image et le contrôle de santé. Exercer le retour arrière sur une cible jetable. Vérifier le graphe et les journaux après une commande. |
| S9 | Prochaine itération proposée | Compléter les statistiques côté Flutter | Accepter US-13 lorsque les tranches horaires concordent avec le total journalier, y compris les jours sans livraison. |

## Journal de validation du sprint 8

- Le [premier pipeline complet](https://github.com/imranelak1/dar-zaafrane/actions/runs/50538499334) sur `51dda5e` a exécuté 19 tests Flutter, 8 tests Spring et le parcours réseau sur PostgreSQL. Il a vérifié la collecte de métriques et de journaux, appliqué Terraform, contrôlé que le second plan était vide et déployé l’application sur kind. L’[exemple du README](../../README.md#ci-et-livraison) permet de retrouver l’image publiée par son empreinte.
- L’[exécution suivante sur la PR](https://github.com/imranelak1/dar-zaafrane/actions/runs/50540666139) a révélé que la confirmation d’un avis pouvait arriver pendant une autre lecture déclenchée par WebSocket. Deux [tests de régression](../../test/remote_state_test.dart) couvrent désormais les deux ordres de réponse.
- La [pull request](https://github.com/imranelak1/dar-zaafrane/pull/1) regroupe la recette à jour. Vérifier les exécutions du dernier commit, la persistance de la commande après remplacement du conteneur et le retour arrière. La revue indépendante et la mise à disposition d’un cluster partagé restent ouvertes.

## Déroulement d’une itération

1. **Planification.** Classer les fiches par priorité, relire les dépendances et définir la capacité disponible avec les personnes présentes. Scinder les fiches trop larges. Reporter dans le CSV le responsable réel et le sprint retenu.
2. **Point d’équipe.** Examiner d’abord les blocages puis les fiches à valider. Pour un blocage, décrire le préalable dans les tâches et lier le suivi. Mettre à jour le CSV au changement d’état.
3. **Revue.** Montrer le parcours ou la vérification technique. Conserver dans la fiche le lien de la version, de la PR ou du test. Pour une anomalie, documenter le comportement observé, la reproduction et le résultat attendu.
4. **Rétrospective.** Consigner les écarts avec le périmètre prévu et retenir une amélioration pour le prochain sprint. Déplacer explicitement les fiches inachevées, en conservant le bilan de clôture dans le commit de suivi.

## Dépendances de livraison

```mermaid
flowchart LR
  A["OPS-01 · CI et rapports"] --> B["OPS-02 · Image publiée"]
  B --> D["OPS-04 · Déploiement"]
  C["OPS-03 · Infrastructure"] --> D
  F["OPS-06 · Revue de la PR"] --> B
  D --> E["OPS-05 · Contrôle du service"]
```

Un déploiement éphémère prouve que les manifestes et les scripts fonctionnent sur une cible de test. La validation d’un environnement partagé nécessite aussi son point d’accès, son responsable et la preuve du retour à la version précédente.
