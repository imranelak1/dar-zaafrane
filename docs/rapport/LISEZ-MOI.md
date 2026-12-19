# Dar Zaafrane · Rapport de projet

Les 18 pages présentent Flutter, Spring Boot, les rôles, le stockage et la validation. Le fichier principal est `main.tex`. Le projet contient les chapitres, les schémas TikZ, les neuf captures d’origine et les polices utilisées. Il se compile indépendamment du dépôt Flutter.

## Modifier et compiler

- Sur Overleaf, importer le fichier ZIP comme nouveau projet, choisir **XeLaTeX** et définir `main.tex` comme document principal.
- Sur ordinateur, ouvrir un terminal à la racine du rapport et lancer les commandes ci-dessous avec une distribution TeX Live incluant le français et TikZ.

```sh
xelatex -interaction=nonstopmode -halt-on-error main.tex
xelatex -interaction=nonstopmode -halt-on-error main.tex
```

Tectonic gère lui-même les passes de compilation avec `tectonic main.tex`. Au premier lancement, il peut télécharger des paquets TeX.

Pour personnaliser la couverture, renseigner les champs facultatifs `\auteur` et `\etablissement` dans `main.tex`. La mise en page commune se trouve dans `mise-en-page.tex`. Le sommaire est composé dans `chapitres/00-ouverture.tex` et les numéros de page sont calculés à la compilation.

## Vérifier les résultats

Le rapport décrit la version connectée de [Dar Zaafrane](https://github.com/imranelak1/dar-zaafrane/tree/main). Les liens du PDF renvoient à la branche `main`. La [procédure de test](https://github.com/imranelak1/dar-zaafrane#vérification) indique comment démarrer une base vierge pour le scénario connecté.

- `annexes/tests.txt` rassemble les résultats des 19 tests Flutter, des 6 tests Spring et du scénario sur quatre sessions. Les deux exécutions de ce scénario sur des bases différentes correspondent au même test.
- `annexes/analyse.txt` présente le résultat de l’analyse statique.
- `annexes/mesure_beyrouth_test.dart` est une mesure du simulateur autonome, distincte des 26 tests. Copier ce fichier dans le répertoire `test/` d’une copie du projet Flutter, puis lancer `flutter test test/mesure_beyrouth_test.dart --reporter expanded` à la racine de cette copie. Comparer avec `annexes/mesure_beyrouth.txt`.
- Pour régénérer la carte, lancer `python3 annexes/carte.py /chemin/vers/dar-zaafrane/lib/data/routes.dart` à la racine du rapport. Le script Python ne fait aucun appel réseau. La figure déjà incluse suffit à la compilation.

## Crédits

Les captures et la police Alexandria proviennent du dépôt. Les photos des menus sont recensées dans [le fichier de crédits](https://github.com/imranelak1/dar-zaafrane/blob/main/assets/dishes/CREDITS.md). Les itinéraires proviennent d’OSRM et des données des [contributeurs OpenStreetMap](https://www.openstreetmap.org/copyright).

Le dossier `polices/` inclut les licences OFL d’Alexandria, de [Source Serif 4](https://github.com/adobe-fonts/source-serif) et de [Source Code Pro](https://github.com/adobe-fonts/source-code-pro).
