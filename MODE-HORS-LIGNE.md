# Dar Zaafrane · Démo locale

[Guide du projet et démarrage du serveur partagé](README.md)

La démo locale permet d’essayer les quatre rôles sur un seul appareil. Sur l’écran de connexion de [l’APK Android](README.md#apk-android), choisir **Démo locale**. Sur le Web, lancer la version autonome avec les commandes ci-dessous. Les données de ce mode restent sur l’appareil. Aucun changement ne se propage au serveur Spring Boot.

<p>
  <img src="docs/captures/mk-desktop-home.png" width="560" alt="L’application dans un téléphone, sur fond de zellige : l’accueil et ses restaurants">
</p>
<p>
  <img src="docs/captures/mk-home.png" width="160" alt="Accueil : cuisines et restaurants">
  <img src="docs/captures/mk-restaurant.png" width="160" alt="La carte d’un restaurant">
  <img src="docs/captures/mk-tracking.png" width="160" alt="Suivi : le livreur arrive au restaurant">
  <img src="docs/captures/mk-kitchen.png" width="160" alt="Back-office du restaurant">
  <img src="docs/captures/mk-courier-offer.png" width="160" alt="Livreur : une course proposée">
</p>
<p>
  <img src="docs/captures/mk-ops.png" width="160" alt="Opérations : la flotte en direct">
  <img src="docs/captures/mk-dark-home.png" width="160" alt="Thème sombre">
  <img src="docs/captures/mk-dish-reviews.png" width="160" alt="Fiche d’un plat et avis">
</p>

## Lancer la version Web autonome

Depuis la racine du projet, avec [les prérequis du client Flutter](README.md#lancer-depuis-les-sources), exécuter ces commandes.

```sh
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=
```

Sur ordinateur, l’application s’affiche dans un téléphone au centre du navigateur. Une fenêtre étroite affiche la vue mobile en plein écran. Pour tester la disposition tablette avec une barre de navigation latérale, ajouter `?cadre=non` à l’adresse affichée par Flutter.

Les tuiles du fond de carte nécessitent Internet. Les trajets et les images de démonstration sont inclus dans l’application. Le fond de carte utilise OpenStreetMap par défaut. Pour choisir les tuiles CARTO, ajouter l’option de compilation `--dart-define=CARTO_KEY=votre_cle`.

## Préparer la démonstration

Les [quatre comptes de test](README.md#comptes-de-test) utilisent le mot de passe `demo1234`. Chaque rôle possède son bouton sur l’écran de connexion. Pour passer d’un rôle à l’autre, se déconnecter puis choisir le compte suivant. **Profil → Réinitialiser la démo** restaure les données d’origine de l’appareil.

## Fonctionnement de la simulation

- **Restaurants** — Six enseignes acceptent et préparent les commandes automatiquement. Au **Riad Zaafrane**, le restaurateur confirme chaque étape ou active le pilote automatique.
- **Ville** — La simulation accélère le temps d’un facteur 15. Une course dure généralement quelques minutes réelles. Les adresses sont rattachées par mots-clés à l’un des six quartiers de Marrakech desservis (Majorelle, Médina, Guéliz, Hivernage, Daoudiate et Kasbah).
- **Livreurs** — Six livreurs simulés circulent à vélo, en scooter ou à moto. Le livreur de démonstration, lorsqu’il est en ligne et actif, a vingt secondes pour accepter une offre. Ensuite, la course revient au livreur libre le plus proche. Le gain de la course correspond à 11 DH plus 2,50 DH par kilomètre, arrondi au dirham.
- **Itinéraires** — Les 42 trajets proviennent d’OSRM et d’OpenStreetMap. Le [script de génération](tool/generate_routes.py) a précalculé un trajet pour chaque couple restaurant-quartier. Pendant la simulation, l’application lit [les tracés locaux](lib/data/routes.dart).
- **Trafic** — La simulation génère jusqu’à quatre commandes de fond simultanées, ou six si le livreur de démonstration attend une offre. Dans l’espace Opérations, « Lancer une vague de commandes » en ajoute jusqu’à quatre.

## Scénario de démonstration

1. **Inscription et connexion** — Choisir « Créer un compte », renseigner un nom, une adresse e-mail et un mot de passe fictif d’au moins huit caractères. Se déconnecter depuis le profil et essayer de se reconnecter.
2. **Accueil** — Revenir au compte **Client** de démonstration. Filtrer les restaurants par cuisine, note, rapidité ou livraison offerte.
3. **Recherche** — Rechercher « kalimera » ou « pois chiches », puis faire varier la catégorie, la note minimale et le filtre « Végétarien ».
4. **Restaurant** — Ouvrir **Beyrouth Mezze**. Choisir un plat pour voir sa photo, son prix, ses ingrédients et ses avis.
5. **Panier** — Ajouter des plats, puis essayer d’en ajouter un d’un autre restaurant. L’application propose de commencer un nouveau panier. Vérifier le minimum de commande et les promotions. `BIENVENUE10` s’applique partout, `MEZZE15` chez Beyrouth Mezze et `ZAAFRANE30` au Riad Zaafrane pour une réduction de 30 DH dès 200 DH de plats.
6. **Paiement fictif** — Le bouton « Remplir » insère la carte de test `4242 4242 4242 4242`. Pour reproduire un refus, essayer `4000 0000 0000 0002`. Le paiement en espèces est aussi disponible.
7. **Suivi** — Observer l’affectation du livreur, son approche du restaurant, le retrait et le trajet vers le client. Le délai évolue au fil de la course.
8. **Avis** — Après la livraison, choisir « Noter mes plats ». Chaque client peut laisser un avis par plat reçu.
9. **Historique** — Modifier son profil puis essayer « Recommander » depuis l’onglet Commandes.
10. **Restaurant** — Se connecter en tant que restaurateur. Avec les données initiales, accepter la commande nº 1041 et marquer la nº 1040 comme prête pour libérer le livreur au comptoir. Les onglets Carte et Promos permettent de modifier l’offre du Riad.
11. **Livreur** — Choisir « Passer en ligne ». Accepter une offre, confirmer le retrait puis la livraison. Consulter les gains crédités.
12. **Opérations** — Toucher un livreur sur la carte pour consulter sa course. Déclencher ensuite une vague de commandes et observer les déplacements.

## Tests de l’interface

[Le scénario automatisé](test/demo_scenario_test.dart) reproduit les étapes principales pour les quatre rôles avec une horloge simulée. Le test avance le temps sans attendre la durée réelle des trajets.

```sh
flutter test test/demo_scenario_test.dart
```

Les tests [de répartition](test/dispatch_test.dart) et [de logique métier](test/app_state_test.dart) vérifient aussi les courses refusées, le trafic de fond, le panier limité à un seul restaurant, les réductions, les comptes et les avis.

## Correspondance avec le cahier des charges

| Fonctionnalité | Où |
|---|---|
| Inscription / connexion | `lib/screens/auth/` |
| Menu (prix, ingrédients, photos, notes) | `lib/screens/client/home_screen.dart`, `restaurant_screen.dart`, `dish_detail_screen.dart` |
| Recherche par catégorie, nom, note | `lib/screens/client/search_screen.dart` |
| Panier et commande | `cart_screen.dart`, `checkout_screen.dart` |
| Suivi sur carte en temps réel | `tracking_screen.dart`, `lib/widgets/live_map.dart` |
| Commentaires et notes | `review_screen.dart` |
| Profil et historique | `lib/screens/shared/profile_screen.dart`, `orders_screen.dart` |
| Back-office (plats, statuts) | `lib/screens/restaurant/` |
| *Optionnel* : paiement test, codes promo, livreur | `checkout_screen.dart`, `promos_screen.dart`, `lib/screens/courier/` |
| *En plus* : opérations (flotte en direct) | `lib/screens/ops/ops_shell.dart` |

## Gestion de l’état local

[AppState](lib/state/app_state.dart) fait avancer la simulation toutes les 500 ms et diffuse les changements aux écrans avec `provider`. La sauvegarde JSON utilise `shared_preferences`. Les comptes locaux servent exclusivement à la démonstration. Leurs mots de passe utilisent un hachage SHA-256 à sel fixe. Employer uniquement des données fictives.

## Crédits

- [Photos et références détaillées par plat](assets/dishes/CREDITS.md) — Unsplash et Pexels. Certaines photos montrent un plat proche de celui proposé.
- [Identité visuelle](DESIGN.md) — motif de zellige, palette Majorelle et police Alexandria sous licence OFL.
- Cartographie © [contributeurs OpenStreetMap](https://www.openstreetmap.org/copyright) et © CARTO avec clé. Itinéraires calculés avec OSRM.
