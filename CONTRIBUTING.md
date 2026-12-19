# Contribuer à Dar Zaafrane

Chaque évolution part d’une fiche du [backlog](docs/planification/backlog.csv) et arrive sur `main` par une pull request relue. L’historique de la version 1.0.0 précède ce processus. Les consignes ci-dessous s’appliquent aux nouvelles contributions.

## Du besoin à la branche

1. Choisir une fiche dans le [tableau de suivi](docs/planification/README.md). Préciser son responsable, son estimation et le résultat observable avec la personne qui la relira.
2. Partir de la dernière version de `main`. Utiliser des minuscules ASCII et des tirets. Pour le panier, on peut créer une branche ainsi.

   ```sh
   git fetch origin
   git switch -c fix/us-04-minimum-panier origin/main
   ```

3. Préférer `feat/` pour une fonctionnalité, `fix/` pour une correction, `test/` pour un scénario, `docs/` pour la documentation, `ci/` pour une automatisation et `infra/` pour le déploiement. Après le préfixe, indiquer l’identifiant et une intention courte, par exemple `infra/ops-04-staging`.
4. Mettre à jour la fiche concernée. Si plusieurs branches modifient le backlog, fusionner leurs lignes dans le CSV, puis régénérer le tableau avec `python3 docs/planification/plan.py --sync`.

## Commits

Conserver les auteurs réels. Regrouper une intention et son test dans un commit relisible. Le titre suit la forme `type(portée): action [ID]`. Le corps explique la raison du changement et les conséquences sur les données ou sur la compatibilité. Exemple de message pour un correctif hypothétique.

```text
fix(panier): recalculer le minimum après un retrait [US-04]

Le bouton de validation restait actif sous le minimum du restaurant.
Rejouer la suppression du dernier article avec une remise active.
```

Avant de pousser, relire `git diff --cached` et exécuter `git diff --cached --check`. Exclure les fichiers `.env`, mots de passe, jetons, clés de signature, configurations Kubernetes personnelles, états Terraform et jeux de données réels. Fournir les paquets compilés dans les artefacts de CI ou les versions publiées.

## Contrôles reproductibles

À la racine du projet, sélectionner les vérifications qui correspondent à la modification. La CI exécute les contrôles du dépôt.

```sh
flutter pub get --enforce-lockfile
dart analyze lib test tool
flutter test --coverage
(cd backend && mvn --batch-mode verify)
python3 docs/planification/plan.py --check
```

Pour toute modification du contrat HTTP, des rôles ou d’une commande, rejouer aussi le [scénario à quatre sessions](README.md#vérification) sur une base jetable. Après une modification d’interface, joindre une capture sur petit écran et vérifier le thème sombre. Pour une évolution d’infrastructure, joindre le résultat du contrôle de configuration et préciser comment revenir à la version précédente.

## Revue et fusion

- Pousser la branche avec `git push -u origin HEAD`. Ouvrir une pull request vers `main` en suivant le [modèle](.github/PULL_REQUEST_TEMPLATE.md). Lier la fiche, expliquer le changement et fournir des résultats vérifiables.
- Une deuxième personne contrôle le diff, reproduit au moins un parcours pertinent et vérifie les droits des quatre rôles si l’API change. Une demande de correction suspend la fusion. Relancer les contrôles après chaque correction et demander une nouvelle lecture du dernier commit.
- Avant la fusion, exiger une approbation indépendante à jour, les contrôles obligatoires au vert et la résolution des conversations. Si aucune personne ne peut relire, laisser la pull request ouverte. La CI ne remplace pas cette approbation.
- Fusionner depuis GitHub. Conserver l’identifiant dans le titre et les coauteurs réels en cas de regroupement de commits. Reporter dans la fiche le lien de la PR fusionnée ou de la validation. Vérifier ensuite la page de santé et l’ouverture de l’application dans l’environnement ciblé.

Le maintien de ces règles dans GitHub relève des responsables du dépôt. Dans le jeu de règles visant `main`, activer les pull requests obligatoires, une approbation, son invalidation après nouvelle modification, la résolution des conversations et les contrôles CI concernés. Désactiver les poussées forcées et la suppression de la branche. Contrôler le réglage effectif du dépôt avant de considérer la protection comme active.
