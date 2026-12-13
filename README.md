# Dar Zaafrane : livraison de repas

Application Flutter de livraison de repas, sur le modèle des grandes plateformes de livraison : **sept restaurants** du Maghreb et de la Méditerranée, une **flotte de livreurs** qui roulent sur de vrais itinéraires de **Marrakech**, des prix en dirhams, et un **suivi en direct** pour le client, le restaurant, le livreur et l’équipe opérations. Elle couvre les 8 fonctionnalités principales et les 10 user stories du cahier des charges, ainsi que les 3 fonctionnalités optionnelles : paiement en mode test, codes promo et application livreur.

Projet de cours. Les restaurants, les plats, les prix, les clients, les livreurs et les avis sont **inventés pour la démonstration**. Les photos de plats sont des images libres de droits (voir [Crédits](#crédits)).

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

## Lancer l’application

Prérequis : Flutter 3.50 ou plus récent (`flutter --version`).

```bash
flutter pub get
flutter run -d chrome      # ou un émulateur Android / un simulateur iOS
flutter test               # 18 tests, dont le test de démonstration
```

Une connexion internet est nécessaire pour les tuiles de la carte. Tout le reste fonctionne hors ligne, y compris les itinéraires.

**Dans un navigateur d’ordinateur**, l’application s’affiche dans un téléphone au centre de l’écran. Sur un vrai téléphone ou dans une fenêtre étroite, elle occupe tout l’écran. Pour voir la mise en page tablette (rail de navigation, carte et panneau côte à côte, commandes en colonnes), ajoutez `?cadre=non` à l’adresse, par exemple `http://localhost:8765/?cadre=non`.

### Carte nette (CARTO)

Le fond de carte **CARTO** (« Voyager » le jour, « Dark Matter » la nuit) est net sur les écrans haute densité grâce à ses tuiles @2x. Depuis le 25 septembre 2026, CARTO exige une **clé gratuite** (usage non commercial, dont l’enseignement : jusqu’à 5 millions de tuiles par mois) :

1. Demander une clé sur <https://carto.com/basemaps/apikey> (un e-mail suffit, pas de compte CARTO).
2. La passer à la compilation :

```bash
flutter run -d chrome --dart-define=CARTO_KEY=votre_cle
flutter build web --release --dart-define=CARTO_KEY=votre_cle
```

Sans clé, l’application utilise les tuiles OpenStreetMap standard, un peu moins nettes, pour que la carte ne soit jamais vide. Pour un usage local, CARTO conseille une clé restreinte à `localhost`.

## Comptes de démonstration

L’écran de connexion propose un bouton par rôle : un appui suffit pour se connecter.

| Rôle | E-mail | Mot de passe | Ce qu’il voit |
|---|---|---|---|
| Client | `client@demo.fr` | `demo1234` | Inès, au 18 avenue Yacoub El Mansour (Majorelle) |
| Restaurateur | `resto@demo.fr` | `demo1234` | Le back-office du **Riad Zaafrane** |
| Livreur | `livreur@demo.fr` | `demo1234` | Youssef, livreur en scooter |
| Opérations | `ops@demo.fr` | `demo1234` | La ville en direct : toute la flotte |

Profil → **Réinitialiser la démo** remet restaurants, plats, commandes, livreurs, avis et codes promo dans leur état d’origine, par exemple avant une soutenance.

## Comment la ville est simulée

Il n’y a pas de serveur : tout est simulé sur l’appareil, en **temps accéléré ×15**. Une course dure environ deux minutes, affichées comme un vrai délai (par exemple « 11 min »).

- **Restaurants.** Six restaurants sont en *pilote automatique* : ils acceptent une commande après quelques secondes et la préparent seuls. Le **Riad Zaafrane** est celui du compte restaurateur : on y accepte et on y annonce « prête » à la main (un interrupteur permet de passer en pilote automatique).
- **Ville.** Les restaurants et les adresses sont dans de vraies rues de Marrakech (les numéros sont inventés). On livre six quartiers : Majorelle, Médina, Guéliz, Hivernage, Daoudiate et Kasbah. Les prix sont en dirhams : un tajine coûte autour de 85 DH, la livraison de 0 à 15 DH.
- **Livreurs.** Six livreurs simulés, à vélo, en scooter ou à moto, attendent dans les six quartiers. Quand une commande est acceptée, la course est d’abord **proposée au livreur de démo** s’il est en ligne et devant l’écran (20 secondes pour accepter), sinon elle part au livreur libre **le plus proche**. Le livreur va au restaurant, attend que la commande soit prête, la récupère, puis roule jusqu’au client. Il touche 11 DH par course, plus 2,50 DH par kilomètre.
- **Itinéraires.** 42 trajets réels dans Marrakech (7 restaurants × 6 quartiers), y compris dans les derbs de la médina, ont été calculés une fois avec OSRM / OpenStreetMap (`tool/generate_routes.py`). L’application n’appelle aucun service de routage.
- **Trafic.** D’autres clients commandent en continu (jusqu’à 4 commandes simulées en même temps) pour que la carte des opérations vive. Le bouton ⚡ « Lancer une vague de commandes » en ajoute quatre d’un coup.

## Scénario de démonstration (environ 6 minutes)

1. **Inscription et connexion** : « Créer un compte » (nom, e-mail, mot de passe d’au moins 8 caractères), puis se déconnecter depuis Profil et se reconnecter. *(US 1, US 2)*
2. **Accueil client** : se connecter en **Client**. Les cuisines (Marocain, Libanais, Turc…) filtrent les restaurants ; les puces trient par note ou par rapidité, ou gardent la « Livraison offerte ». Chaque carte montre la note, le délai et les frais. *(US 3)*
3. **Recherche** : la barre de recherche trouve un restaurant (« kalimera »), un plat ou un ingrédient (« pois chiches »), avec filtres par catégorie, note minimale et « Végétarien ». *(US 4)*
4. **Un restaurant** : ouvrir **Beyrouth Mezze**. La carte est groupée par catégorie, avec photos, prix, ingrédients et notes ; toucher un plat ouvre sa fiche et ses avis. *(US 3)*
5. **Panier** : ajouter des plats. Ajouter un plat d’un autre restaurant propose de commencer un nouveau panier : une commande vient d’un seul restaurant. Le minimum de commande est vérifié ; le code `BIENVENUE10` fonctionne partout, `MEZZE15` seulement chez Beyrouth Mezze, `ZAAFRANE30` (30 DH dès 200 DH) seulement au Riad. *(US 5)*
6. **Paiement test** : « Remplir » insère la carte `4242 4242 4242 4242` ; la carte `4000 0000 0000 0002` est refusée, pour montrer le cas d’erreur. Le paiement en espèces est aussi possible.
7. **Suivi en temps réel** : la commande est acceptée, un livreur est affecté (nom, véhicule, note) et se rend au restaurant (trajet en pointillés), puis roule vers le client. Le délai et l’heure d’arrivée se mettent à jour. Un bandeau au-dessus de la navigation garde la commande à portée de pouce. *(US 6)*
8. **Avis** : une fois la commande livrée, « Noter mes plats ». Seuls les plats reçus peuvent être notés, un avis par plat et par client. *(US 7)*
9. **Profil et historique** : modifier ses informations ; l’onglet Commandes liste les commandes par restaurant, avec « Recommander ». *(US 8)*
10. **Restaurant** : se connecter en **Restaurateur**. « Accepter la commande » sur la n° 1041, puis « Commande prête » sur la n° 1040 : le livreur qui attendait au comptoir part aussitôt. Chaque fiche dit où en est le livreur (« Salma I. (vélo) arrive dans 11 min »). Onglets Carte et Promos : gestion des plats et des codes du restaurant. *(US 9, US 10)*
11. **Livreur** : se connecter en **Livreur**, « Passer en ligne ». Une course est proposée en quelques secondes avec le restaurant, l’adresse, les distances et le gain : l’accepter, confirmer le retrait au restaurant, puis la livraison. L’onglet Gains récapitule les courses.
12. **Opérations** : se connecter en **Opérations**. La carte montre tous les livreurs, colorés selon leur étape (disponible, vers le restaurant, en livraison) ; toucher un livreur affiche sa course. ⚡ lance une vague de commandes : les livreurs partent en même temps.

## Test de démonstration

`test/demo_scenario_test.dart` joue ce scénario de bout en bout dans la vraie interface, rôle par rôle, avec un temps simulé déterministe (aucun réseau, aucune attente réelle) :

```bash
flutter test test/demo_scenario_test.dart
```

1. **Client** : filtre « Libanais », commande chez Beyrouth Mezze, refus de mélanger deux restaurants, paiement en espèces, suivi jusqu’à la livraison (le délai baisse quand le livreur approche), avis 5 étoiles.
2. **Restaurateur** : accepte la n° 1041, annonce la n° 1040 prête, le livreur part ; active le pilote automatique.
3. **Livreur** : passe en ligne, reçoit et accepte une offre, confirme le retrait puis la livraison, et son gain est crédité.
4. **Opérations** : lance une vague de commandes ; au moins quatre livreurs roulent en même temps.

Les autres tests (`test/dispatch_test.dart`, `test/app_state_test.dart`) vérifient la logique : répartition des courses, restaurants manuels et automatiques, offres refusées, trafic de fond, panier mono-restaurant, codes promo, comptes et avis.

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

## Architecture

```
lib/
  main.dart                  point d’entrée, thème, aiguillage selon le rôle connecté
  models/models.dart         utilisateurs, restaurants, plats, avis, commandes, livreurs, codes promo
  data/seed.dart             comptes, carte du Riad, commandes de départ
  data/seed_marketplace.dart restaurants voisins, leurs cartes, la flotte, les clients simulés
  data/routes.dart           42 itinéraires précalculés (généré par tool/generate_routes.py)
  state/app_state.dart       état global et simulation (pilote automatique, répartition, trajets, trafic)
  state/cart.dart            panier mono-restaurant et code promo
  utils/geo.dart             position le long d’un trajet, distance restante
  theme/                     thème Material 3 « Majorelle » et jetons de marque
  widgets/                   zellige, cartes en direct, carte de restaurant, étapes de commande…
  screens/                   écrans par rôle : auth, client, restaurant, courier, ops, shared
test/                        logique métier, simulation et test de démonstration
tool/generate_routes.py      précalcul des itinéraires (lancé une seule fois)
```

- **Gestion d’état** : `provider`. `AppState` est la seule source de vérité. Quand le restaurant accepte une commande ou qu’un livreur la récupère, tous les rôles le voient immédiatement.
- **Simulation** : une minuterie fait avancer la ville toutes les 500 ms (`AppState.simulate` dans les tests). Pour passer en production, il faudrait un backend (Firebase ou Supabase), la position GPS des livreurs et un vrai service de répartition.
- **Persistance** : `shared_preferences` (JSON). Les données survivent au redémarrage.
- **Sécurité** : les mots de passe sont hachés (SHA-256), ce qui suffit pour une démo locale. Un vrai service hacherait côté serveur, avec bcrypt ou argon2.
- **Accessibilité** : contraste AA, cibles tactiles de 48 dp, libellés pour les lecteurs d’écran, thème sombre, et respect du réglage « réduire les animations ».

## Identité visuelle

Le bleu du jardin Majorelle encadre chaque écran, carrelé ton sur ton d’étoiles de zellige à huit branches (khatam). Sous chaque en-tête court une frise de zellige, comme le soubassement d’un riad. Chaque restaurant a son médaillon étoilé à ses initiales, sur les cartes, dans les listes et sur la carte de la ville. Les étapes de commande, les notes et les puces reprennent la même étoile. Le citron est réservé à ce qui appartient à l’utilisateur à l’instant : sélection, panier, étape en cours, et son livreur sur la carte. Détails dans [`DESIGN.md`](DESIGN.md).

## Limites connues

- Aucun backend : chaque appareil a ses propres données. La démonstration multi-rôles se fait sur un seul appareil en changeant de compte.
- L’adresse de livraison n’est pas géocodée : elle est rattachée à l’un des six quartiers de démonstration (Majorelle, Médina, Guéliz, Hivernage, Daoudiate, Kasbah) d’après ses mots-clés (« Guéliz », « derb Dabachi », « rue El Araich »…).
- Le paiement est simulé : aucune donnée bancaire n’est envoyée nulle part.
- Le fond CARTO demande une clé (voir plus haut) ; sans clé, la carte utilise OpenStreetMap.

## Crédits

- **Photos** : Unsplash et Pexels, sous leurs licences respectives. Le détail par photo est dans [`assets/dishes/CREDITS.md`](assets/dishes/CREDITS.md). Quelques photos sont des approximations : le zaalouk est représenté par un caviar d’aubergine persan, les cornes de gazelle par des croissants aux amandes, la pastilla par une pastilla sucrée ; l’ayran, le lablabi, la méchouia et les sfenj sont des plats proches, signalés dans le fichier de crédits.
- **Police** : Alexandria (Google Fonts, licence OFL).
- **Carte** : © contributeurs OpenStreetMap, © CARTO (avec clé). Itinéraires vélo calculés une fois avec OSRM.
