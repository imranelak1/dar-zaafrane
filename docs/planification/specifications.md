# Spécifications fonctionnelles et techniques

**Dar Zaafrane** · Marrakech · Référence produit [v1.0.0](https://github.com/imranelak1/dar-zaafrane/releases/tag/v1.0.0) · [Plan et avancement](sprints.md) · [Maquettes](../maquettes/README.md)

## Objectif de la démonstration

Quatre personnes doivent pouvoir traiter **la même commande** depuis quatre sessions. Le client voit le prix qu’il va payer, la cuisine prépare la commande, le livreur confirme les deux remises et les opérations suivent la course. Le test décisif consiste à retrouver le même numéro de commande et le même statut final chez tous les acteurs autorisés.

Le jeu initial comprend sept restaurants fictifs, 47 plats et six quartiers de Marrakech. Le téléphone peut aussi faire une démonstration sans serveur. Les données de ce mode restent sur l’appareil. La carte de fond nécessite un accès réseau. Le projet simule le paiement, le trajet et les revenus du livreur. Il n’effectue aucun débit bancaire et ne collecte aucune position GPS.

## Parcours à valider

Les identifiants renvoient au [backlog](backlog.csv). Les critères ci-dessous guident la recette manuelle. La colonne « Vérification » indique un scénario automatisé ou une manipulation à effectuer sur une base d’essai.

| ID | Besoin | Critère d’acceptation | Vérification |
| --- | --- | --- | --- |
| US-01 | Créer un compte et retrouver son espace | L’inscription crée un client. Un mauvais mot de passe est refusé. Un client ne peut pas accepter une commande à la place de la cuisine. | [Tests Spring](../../backend/src/test/java/ma/darzaafrane/ApiTest.java), [scénario partagé](../../test/connected.dart) |
| US-02 | Trouver un plat compatible avec ses préférences | La recherche par ingrédient tolère les accents. Le filtre végétarien exclut les autres plats. Le tri croissant respecte les prix. | Rechercher « pois chiches », filtrer et réinitialiser dans [la recherche](../../lib/screens/client/search_screen.dart). |
| US-03 | Consulter la carte et les détails d’un plat | Un plat présente son restaurant, son prix et ses ingrédients. Une indisponibilité empêche l’ajout au panier. | Comparer la [carte](../captures/mk-restaurant.png) à la [fiche](../captures/mk-dish-reviews.png), puis masquer un plat en cuisine. |
| US-04 | Chiffrer et commander son panier | Le panier regroupe les plats d’un établissement. La cuisine reçoit la commande après validation. Un mélange de restaurants ou un prix falsifié ne peut pas modifier le calcul serveur. | [Panier](../../test/app_state_test.dart), [API](../../backend/src/test/java/ma/darzaafrane/ApiTest.java), cas à 205 DH ci-dessous. |
| US-05 | Suivre la course | La carte représente le restaurant, le quartier et le livreur affecté. Le statut suit les étapes de la livraison puis le marqueur mobile disparaît. | [Suivi](../captures/mk-tracking.png) et [test du parcours client](../../test/demo_scenario_test.dart). |
| US-06 | Consulter son historique et donner un avis | Un client peut noter de 1 à 5 un plat livré. Un second avis du même client sur ce plat remplace le premier. | [État local](../../test/app_state_test.dart), [scénario partagé](../../test/connected.dart). |
| US-07 | Tenir à jour sa carte | Le restaurateur peut créer, modifier, désactiver et retirer ses plats. Il ne peut pas modifier ceux d’un autre établissement. | Créer un plat témoin, modifier son prix, vérifier la fiche client puis le retirer. Contrôler un identifiant étranger dans [le contrôleur](../../backend/src/main/java/ma/darzaafrane/MarketController.java). |
| US-08 | Publier une promotion | Le code ne s’applique que si le restaurant, le seuil d’achat et son état le permettent. Le retrait du code rétablit le total normal. | [Calcul du panier](../../test/app_state_test.dart), essai de création et suppression en cuisine. |
| US-09 | Préparer les commandes | En mode manuel, la cuisine accepte puis signale une commande prête. Le statut « En livraison » attend le retrait. | [Test du rôle restaurateur](../../test/demo_scenario_test.dart). |
| US-10 | Accepter, retirer et livrer | Le livreur en ligne reçoit une offre. Le retrait anticipé échoue. La remise libère le livreur et crédite son gain une seule fois. | [Affectation et refus](../../test/dispatch_test.dart), [commande connectée](../../test/connected.dart). |
| US-11 | Superviser la flotte | Une vague ajoute des commandes aux restaurants ouverts en pilote automatique. Les compteurs et la carte reflètent les courses actives. | [Test des opérations](../../test/demo_scenario_test.dart). |
| US-12 | Retrouver son profil sur plusieurs formats | Un profil valide persiste. La navigation passe en colonne latérale à 840 pixels logiques. Le thème suit le système. | [Test du profil](../../backend/src/test/java/ma/darzaafrane/ApiTest.java), essai à 390 et 1024 pixels avec `?cadre=non` et changement de thème. |

## Règles métier

1. **Prix.** Toutes les écritures monétaires utilisent des centimes entiers. Le serveur relit le prix et la disponibilité de chaque plat, accepte de 1 à 20 exemplaires par ligne et valide le minimum de commande. Il applique au plus un code de réduction et ajoute la livraison.
2. **Identité.** Le rôle vient du compte authentifié. La lecture de l’état est filtrée et chaque écriture est contrôlée séparément. Une modification du mot de passe révoque les anciens jetons.
3. **Affectation.** Une course est liée à un seul livreur. Dans la démonstration, le livreur connecté dispose de 20 secondes pour répondre à une offre. Un refus ou une expiration permet la relève par la simulation.
4. **Remise.** Le retrait exige la présence au restaurant et un repas prêt. La livraison exige une course en livraison et une arrivée chez le client. La commande, les gains et la disponibilité évoluent dans la même transaction.
5. **Géographie.** Des mots-clés associent chaque adresse à un quartier. À défaut, l’algorithme choisit un quartier de manière déterministe. Le tracé contient des points prédéfinis et la position est calculée selon la fraction de distance parcourue.

## Scénario de référence

Sur une base vierge, connecter les [quatre comptes de test](../../README.md#comptes-de-test) avec des sessions distinctes. Laisser le pilote automatique du Riad désactivé, puis mettre le livreur en ligne.

| Action | Observation attendue |
| --- | --- |
| Le client commande deux tajines d’agneau au Riad pour Majorelle avec `ZAAFRANE30`. | 2 × 110 DH + 15 DH de livraison − 30 DH de remise = **205 DH**, soit 20 500 centimes. |
| Le client essaie d’accepter la commande. Le restaurateur fait ensuite la même demande. | Le premier appel échoue. Le second ouvre la préparation et déclenche l’affectation. |
| Le livreur accepte et tente un retrait avant la préparation. | Le serveur refuse. La commande reste en préparation. |
| La cuisine indique que la commande est prête. À son arrivée, le livreur confirme le retrait puis la remise chez le client. | La commande passe successivement en livraison et à l’état livré. Les opérations constatent la disponibilité du livreur. |
| Le client consulte l’historique et dépose un avis de cinq étoiles. | Le plat livré porte le nouvel avis. |

Le [test d’intégration](../../test/connected.dart) automatise ce parcours sur une base dédiée. Le [guide de vérification](../../README.md#vérification) précise la procédure de démarrage.

## Architecture et contrats

```mermaid
flowchart LR
  subgraph Clients
    Android["APK Flutter"]
    Web["Flutter Web"]
  end
  Android -->|Démo locale| Local["AppState et SharedPreferences"]
  Android -->|Serveur| API["Spring Boot · HTTP /api"]
  Web -->|Même origine| API
  API --> Auth["Spring Security · JWT"]
  Auth --> Core["Contrôleurs et règles métier"]
  Clock["Horloge de simulation"] --> Core
  Core -->|JDBC| DB[("PostgreSQL ou H2")]
  Core -->|Transaction validée| WS["WebSocket /ws"]
  WS -->|refresh| Android
  WS -->|refresh| Web
  Android --> Tiles["Tuiles OpenStreetMap ou CARTO"]
  Web --> Tiles
```

Le serveur peut fournir Flutter Web et l’API sur la même origine. En mode connecté, les deux clients utilisent [le même adaptateur Dart](../../lib/state/remote_state.dart). Un message WebSocket signale une modification sans inclure le contenu des commandes. Chaque client redemande l’état autorisé. Une lecture toutes les cinq secondes permet de rattraper un événement manqué. Après une réponse incertaine à un achat, vérifier l’historique avant une nouvelle tentative.

| Couche | Responsabilité et emplacement |
| --- | --- |
| Interface | [Écrans par rôle](../../lib/screens/), [widgets](../../lib/widgets/), [thème](../../lib/theme/). Les boutons lancent les actions et les vues suivent `AppState` et `Cart` via Provider. |
| Données locales | [Modèles](../../lib/models/models.dart), [données initiales et itinéraires](../../lib/data/), [géométrie](../../lib/utils/geo.dart). Les 42 trajets sont générés à l’avance avec [OSRM](../../tool/generate_routes.py). |
| Contrat réseau | [API et paramètres](../../backend/README.md#api-et-synchronisation). JSON sur HTTP, en-tête `Authorization: Bearer <jeton>`, `GET /api/state` et mutations par rôle. Les identifiants de démonstration sont publics. |
| Serveur Java | [Spring Boot](../../backend/src/main/java/ma/darzaafrane/) associe le profil, l’authentification BCrypt, les droits, les opérations sur le marché et l’horloge de simulation. |
| Persistance | `dz_accounts` conserve les comptes. `market_state` conserve un document JSON verrouillé pour les écritures. Le serveur démarre avec H2 par défaut. PostgreSQL conserve les données sur volume dans l’environnement conteneurisé. |
| Qualité et livraison | [Tests Flutter](../../test/), [tests Spring](../../backend/src/test/), [automatisations GitHub](../../.github/workflows/). Le profil Maven `web` incorpore les fichiers Flutter au JAR. |

## Contraintes et décisions d’exploitation

- **Cohérence.** Conserver une seule réplique de l’application tant que chaque serveur lance sa propre horloge et que les écritures verrouillent une ligne unique. Avant une montée en charge, isoler l’horloge et séparer les transactions par commande.
- **Réseau.** Réserver les comptes de démonstration à un environnement de test contrôlé. Sur le téléphone, relier le port 8080 du Mac par USB ou compiler avec une origine HTTPS. Un déploiement ouvert impose une gestion distincte des comptes et des secrets.
- **Livraison.** La cible est une image de l’application Flutter Web et Spring Boot avec PostgreSQL séparé. Compose sert au démarrage local. Terraform et Kubernetes servent au déploiement en environnement de validation. L’APK reste un livrable Android distinct.
- **Exploitation.** Vérifier le démarrage par `GET /api/health` puis la connexion et le traitement d’une commande. Le tableau de bord doit rapprocher le trafic HTTP, les erreurs, la latence et l’activité de livraison des journaux du serveur. Aucun jeton, mot de passe ou contenu du panier ne doit apparaître dans les étiquettes de métriques.
- **Preuves.** Les dates des sprints, l’état des travaux et les contrôles restant à exécuter figurent dans le [suivi](sprints.md). Toute extension des règles métier doit d’abord préciser le scénario touché et son critère de réception.
