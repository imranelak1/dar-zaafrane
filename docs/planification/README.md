# Planification de Dar Zaafrane

[Spécifications et critères de recette](specifications.md) · [Maquettes](../maquettes/README.md) · [Sprints et bilan](sprints.md) · [Backlog CSV](backlog.csv) · [Contributions et revues](../../CONTRIBUTING.md)

## Ouvrir le tableau de suivi

Depuis une copie du dépôt, ouvrir [tableau.html](tableau.html) dans un navigateur. Sur GitHub, télécharger le fichier HTML avant de l’ouvrir. Le tableau contient les fiches et fonctionne sans serveur. Les liens vers le code et les documents locaux fonctionnent depuis l’arborescence du dépôt.

- **Rechercher** un identifiant, un acteur, un besoin ou une tâche. Combiner les filtres de sprint, de priorité et d’état. La barre indique la somme des points livrés divisée par la somme des points visibles.
- **Ouvrir une fiche** pour lire le besoin et son critère de réception. Changer son état, ses tâches, son responsable ou son estimation, puis choisir **Appliquer**. Une tâche par ligne suffit.
- **Créer une fiche** avec un identifiant unique et un résultat vérifiable. Les éventuels blocages sont décrits dans les tâches et reliés au préalable par la référence.
- **Exporter le CSV** avant de fermer la page. Le téléchargement contient toutes les fiches, même filtrées. Une modification dans un onglet reste locale et n’est partagée avec personne tant qu’elle n’est pas intégrée au dépôt.

## Enregistrer et partager

Le fichier [backlog.csv](backlog.csv) fait foi. Remplacer ce fichier par le CSV exporté ou le modifier directement en UTF-8 avec une virgule comme séparateur. Depuis la racine, actualiser ensuite le tableau et les totaux des sprints avec Python 3.9 ou plus récent.

```sh
python3 docs/planification/plan.py --sync
python3 docs/planification/plan.py --check
git diff -- docs/planification
```

La première commande synchronise les données dans le HTML et le tableau de bilan Markdown. La seconde échoue si une fiche est invalide, si une référence locale manque ou si les vues ont divergé. Ouvrir une pull request avec les trois fichiers. En cas de conflit, rapprocher les lignes du CSV selon leur identifiant avant de relancer les deux commandes. L’historique Git conserve les affectations et les changements d’état.

## Conventions de gestion

| Champ | Règle |
| --- | --- |
| Identifiant | `US` pour les usages du produit, `TECH` pour la réalisation, `PLAN` pour la conception et `OPS` pour la livraison et l’exploitation. Exemple `US-04`. |
| Sprint | `S` suivi du numéro d’itération. Le [plan](sprints.md) précise les semaines imposées et les lots proposés. |
| Priorité | P1 conditionne la démonstration ou la livraison. P2 apporte une amélioration attendue. P3 désigne une amélioration différable. |
| Points | Estimation relative de la fiche entière, tâches comprises. 1 ou 2 pour une modification ciblée, 3 pour un écran simple, 5 pour un parcours avec plusieurs états, 8 pour une intégration entre acteurs. Revoir le découpage d’une fiche à 13 points avant de l’engager. |
| Responsable | Nom ou identifiant de la personne qui accepte la fiche. Laisser vide en attendant son accord. |
| État | **À faire** avant démarrage. **En cours** pendant la réalisation. **À valider** quand il reste une recette ou une revue. **Livré** quand la fonctionnalité est disponible avec une référence. **Bloqué** quand un préalable explicite manque. |
| Besoin et réception | La fiche explicite le rôle, le besoin, son objectif, les tâches et un résultat observable. Le séparateur ` • ` marque les tâches dans le CSV. |
| Référence | Chemin depuis la racine ou lien HTTPS vers une PR, un test ou un livrable. Pour une fiche livrée, ce champ est obligatoire. Un lien vers une implémentation ne prouve pas l’exécution d’un test. |

Les fonctionnalités déjà disponibles dans la version 1.0.0 sont qualifiées de livrées à partir du code, des tests et des versions publiées. L’affectation à un sprint est une proposition de découpage. Aucune présence, approbation ou durée de travail n’est déduite de l’historique Git.
