# Dar Zaafrane · Livraison de repas à Marrakech

[Version à télécharger](https://github.com/imranelak1/dar-zaafrane/releases/latest) · [Rapport PDF](docs/Dar-Zaafrane-Rapport.pdf) · [Sources LaTeX](docs/rapport/main.tex) · [API et configuration](backend/README.md)

Dar Zaafrane permet de suivre une commande du panier à la livraison. **Flutter** propose quatre espaces pour le client, le restaurateur, le livreur et l’équipe des opérations. **Spring Boot** partage les commandes entre ces espaces, même sur des appareils différents.

Le jeu de démonstration réunit **7 restaurants, 47 plats et 42 itinéraires** dans six quartiers de Marrakech. Les prix sont en dirhams. Les comptes et les établissements sont fictifs. Le paiement et le déplacement des livreurs sont simulés.

<p>
  <img src="docs/captures/mk-home.png" width="22%" alt="Client, recherche de restaurants par cuisine">
  <img src="docs/captures/mk-kitchen.png" width="22%" alt="Restaurateur, commandes à préparer">
  <img src="docs/captures/mk-courier-offer.png" width="22%" alt="Livreur, proposition de course et gain estimé">
  <img src="docs/captures/mk-ops.png" width="22%" alt="Opérations, suivi de la flotte sur la carte de Marrakech">
</p>

## Repères pour l’équipe

| Besoin | Documents et outils |
| --- | --- |
| Comprendre le projet | [Spécifications fonctionnelles et techniques](docs/planification/specifications.md) · [Architecture](#architecture) |
| Parcourir les écrans | [12 maquettes dans Figma](https://www.figma.com/design/raqZ6dz43PjUx1ULJIp4Es?node-id=2-2) · [Aperçu et liens vers les user stories](docs/maquettes/README.md) |
| Suivre les sprints | [Tableau interactif à ouvrir localement](docs/planification/tableau.html) · [Backlog, tâches et estimations](docs/planification/backlog.csv) · [Bilan par sprint](docs/planification/sprints.md) · [Mise à jour du tableau](docs/planification/README.md) |
| Contribuer et livrer | [Branches, commits et revue avant fusion](CONTRIBUTING.md) · [CI et livraison](#ci-et-livraison) · [Kubernetes et Terraform](docs/deploiement.md) · [Supervision](docs/observabilite.md) |

## Essayer l’application

[Télécharger l’APK Android](https://github.com/imranelak1/dar-zaafrane/releases/latest/download/Dar-Zaafrane.apk) · [Télécharger le JAR pour ordinateur](https://github.com/imranelak1/dar-zaafrane/releases/latest/download/Dar-Zaafrane.jar)

### Démonstration sur ordinateur

Avec Java 17 ou plus récent, télécharger `Dar-Zaafrane.jar` puis exécuter cette commande dans le dossier de téléchargement.

```sh
java -jar Dar-Zaafrane.jar
```

Ouvrir [l’application](http://127.0.0.1:8080/) dans plusieurs onglets pour tester les rôles en parallèle. Le JAR contient l’interface Flutter Web et le serveur. Il crée une base H2 persistante dans le dossier `data/` du répertoire de lancement.

Le [contrôle de disponibilité](http://127.0.0.1:8080/api/health) renvoie `{"status":"UP"}` quand le serveur est prêt. Pour essayer la mise en page tablette, ouvrir [la vue sans cadre](http://127.0.0.1:8080/?cadre=non).

### Application complète avec Docker Compose

Depuis la racine du dépôt, utiliser Docker avec Compose v2, Bash, OpenSSL et Python 3. Tant que la contribution DevOps est en revue, sélectionner la branche `feat/devops-staging`. Si le JAR occupe le port 8080, l’arrêter ou exécuter `export APP_PORT=18080` avant le démarrage.

```sh
./scripts/init-env.sh
docker compose up -d --build --wait
./monitoring/check.sh
```

Le [Dockerfile](Dockerfile) compile Flutter Web et Spring Boot dans une même image. [Compose](compose.yaml) démarre aussi PostgreSQL, Prometheus, Alloy, Loki et Grafana. Ouvrir [Dar Zaafrane](http://127.0.0.1:8080/) ou [le port alternatif](http://127.0.0.1:18080/), puis [suivre une commande](docs/observabilite.md) dans [Grafana](http://127.0.0.1:3000/d/dar-zaafrane) avec `admin` et la valeur de `GF_SECURITY_ADMIN_PASSWORD` dans `.env`.

Pour arrêter les services en conservant les volumes, lancer `docker compose down`. Garder le fichier local `.env` avec ces volumes et ne jamais le publier.

### APK Android

Sur Android 7 ou plus récent, télécharger `Dar-Zaafrane.apk` et l’ouvrir pour lancer l’installation. L’APK universel est compilé en mode `release` et signé avec une clé de débogage pour le projet de cours.

- **Démo locale** est le mode initial. Les comptes et les commandes restent sur le téléphone. Pour un premier essai en solo, commander chez Beyrouth Mezze où la cuisine et la livraison sont automatiques.
- **Serveur** partage les commandes avec le navigateur. Lancer le JAR sur l’ordinateur, relier le téléphone en débogage USB ou démarrer un émulateur, puis exécuter `adb reverse tcp:8080 tcp:8080` avec les outils Android Platform Tools. Se déconnecter si nécessaire, puis choisir « Serveur » sur l’écran de connexion. L’APK utilise alors `http://127.0.0.1:8080` sur l’appareil et ADB transfère ce trafic à l’ordinateur.

<details>
<summary>Écran de connexion de l’APK sur Android 15</summary>

<img src="docs/captures/connexion-android.png" width="320" alt="Écran de connexion sur Android 15 avec les choix Démo locale et Serveur et les quatre comptes de test">

L’[essai d’installation](https://github.com/imranelak1/dar-zaafrane/actions/runs/50467393605) a lancé l’APK de la version 1.0.0 sur un émulateur Pixel 6. Cette capture montre le mode initial.

</details>

## Comptes de test

Choisir un bouton de rôle à l’écran de connexion ou saisir l’adresse correspondante. Le mot de passe commun est **`demo1234`**. Utiliser uniquement des données fictives.

| Rôle | Adresse | Actions disponibles |
| --- | --- | --- |
| Client | `client@demo.fr` | Rechercher et filtrer les plats, commander, suivre une livraison, consulter l’historique et laisser un avis. |
| Restaurateur | `resto@demo.fr` | Gérer les plats, les promotions et les commandes du Riad Zaafrane. |
| Livreur | `livreur@demo.fr` | Accepter une course, confirmer le retrait et la livraison, consulter ses gains. |
| Opérations | `ops@demo.fr` | Voir la flotte et déclencher une vague de commandes simulées. |

### Reproduire une livraison à quatre rôles

Utiliser un onglet par rôle sur le même serveur, avec le jeu de données initial. Garder le **pilote automatique** du Riad Zaafrane désactivé.

1. **Livreur** — sélectionner « Passer en ligne » avant que le restaurant accepte la commande.
2. **Client** — au Riad Zaafrane, commander deux tajines d’agneau aux pruneaux et saisir `ZAAFRANE30`. Le total est de **205 DH** pour deux plats à 110 DH, 15 DH de livraison et 30 DH de réduction. Choisir le paiement en espèces et relever le numéro de commande.
3. **Restaurateur** — repérer ce numéro et sélectionner « Accepter la commande ». Le livreur dispose alors de **20 secondes** pour choisir « Accepter la course ». Une fois le délai écoulé, un livreur simulé peut prendre le relais.
4. **Restaurateur** — sélectionner « Commande prête ». À son arrivée au restaurant, le livreur confirme « Commande récupérée », puis « Commande livrée » chez le client.
5. **Opérations** — suivre le trajet sur la carte. Après la remise, vérifier les gains dans l’espace livreur et noter le plat dans l’espace client.

## Lancer depuis les sources

| Composant | Prérequis |
| --- | --- |
| Application | Git, Flutter 3.50 avec Dart 3.14 ou une version compatible avec [pubspec.yaml](pubspec.yaml), Chrome pour le Web. |
| Serveur | JDK 17 ou plus récent, Maven. Docker Compose est facultatif pour une base PostgreSQL locale. |
| Compilation Android | JDK 17, SDK Android 36 et licences acceptées. Vérifier l’environnement avec `flutter doctor`. |

```sh
git clone https://github.com/imranelak1/dar-zaafrane.git
cd dar-zaafrane
flutter pub get
```

Dans le **premier terminal**, démarrer l’API avec H2 depuis la racine du dépôt. Si le JAR de démonstration occupe déjà le port 8080, l’arrêter d’abord.

```sh
cd backend
mvn spring-boot:run
```

Dans un **second terminal**, lancer Flutter Web depuis la racine du dépôt.

```sh
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

La variable `API_BASE_URL` désigne la racine du serveur, sans suffixe `/api`. Sur l’émulateur Android standard en débogage, utiliser `http://10.0.2.2:8080` pour joindre le serveur de l’ordinateur. Le transfert ADB décrit dans la [section Android](#apk-android) fonctionne également en développement.

### Choisir le stockage

| Mode | Où sont les données ? | Comment le lancer ? |
| --- | --- | --- |
| Serveur avec H2 | Fichier local du serveur, partagé entre les sessions. | Démarrage par défaut de Spring Boot. |
| Serveur avec PostgreSQL | Volume de la base PostgreSQL 16. | Lancer [la pile complète](#application-complète-avec-docker-compose) ou [la base seule avec JDBC](backend/README.md#utiliser-postgresql). |
| Autonome | `shared_preferences` sur chaque appareil ou navigateur. | `flutter run -d chrome --dart-define=API_BASE_URL=` |

Ces trois jeux de données restent indépendants. En [mode autonome](MODE-HORS-LIGNE.md), changer de compte sur le même appareil pour jouer plusieurs rôles. **Profil → Réinitialiser la démo** restaure les données locales. Le fond de carte nécessite une connexion Internet dans tous les modes.

### Reconstruire les livrables

Depuis la racine, créer l’interface Web puis l’inclure dans le JAR avec le profil Maven `web`. Avec `same-origin`, Flutter se connecte au serveur qui fournit la page.

```sh
flutter build web --release --no-web-resources-cdn --dart-define=API_BASE_URL=same-origin
(cd backend && mvn clean package -Pweb)
java -jar backend/target/dar-zaafrane-1.0.0.jar
```

Pour produire l’APK avec le sélecteur « Démo locale » / « Serveur », exécuter la commande suivante. Le résultat se trouve dans `build/app/outputs/flutter-apk/app-release.apk`.

```sh
flutter build apk --release --dart-define=DEMO_MODES=true
```

Pour joindre un autre serveur, ajouter `--dart-define=API_BASE_URL=https://example.org` en remplaçant le domaine par celui du serveur. Pour une version autonome uniquement, remplacer `--dart-define=DEMO_MODES=true` par `--dart-define=API_BASE_URL=`.

### Vérifier l’APK sur GitHub

La [compilation Android](.github/workflows/android.yml) lance les tests Flutter, produit un APK et vérifie la signature ainsi que les bibliothèques ARM 32 bits, ARM 64 bits et x86-64. Le fichier `Dar-Zaafrane.apk.sha256` permet de contrôler le téléchargement avec `shasum -a 256 -c Dar-Zaafrane.apk.sha256`.

Dans GitHub Actions, lancer [le test d’installation](.github/workflows/android-install.yml) en indiquant le numéro de l’exécution de compilation disponible dans son URL après `/actions/runs/`. Ce test reprend le même APK, l’installe sur un émulateur Android 15 et enregistre une capture de l’écran de connexion. Les fichiers temporaires de compilation restent accessibles quatorze jours. Les livrables publiés restent dans [Releases](https://github.com/imranelak1/dar-zaafrane/releases).

## Architecture

- **Interface Flutter** — [les écrans](lib/screens/) se répartissent par rôle. `provider` diffuse les changements de [l’état de l’application](lib/state/app_state.dart) et du [panier](lib/state/cart.dart). Le thème suit le mode clair ou sombre du système.
- **Accès au serveur** — [le client Dart](lib/state/remote_state.dart) envoie les actions en HTTP avec un jeton JWT gardé en mémoire. Le WebSocket `/ws` signale une modification par `refresh`. Chaque session relit alors `GET /api/state` avec ses droits. Une lecture toutes les cinq secondes rattrape les événements manqués.
- **Authentification et règles métier** — [Spring Security et les contrôleurs](backend/src/main/java/ma/darzaafrane/) vérifient les sessions, les rôles et les droits sur chaque commande. Le serveur hache les mots de passe avec BCrypt et recalcule les prix, remises et frais à partir de son catalogue.
- **Persistance et simulation** — la table `dz_accounts` contient les comptes. Une transaction verrouille la ligne JSON de `market_state` pendant une modification de la flotte ou des commandes. Une seule instance Spring Boot fait avancer la simulation. Ce modèle convient à la démonstration et sérialise les écritures.

## Vérification

Depuis la racine, lancer l’analyse statique, les tests Flutter de logique et d’interface puis les tests Spring avec MockMvc et H2 en mémoire.

```sh
dart analyze
flutter test --coverage
(cd backend && mvn verify)
```

Le [test connecté](test/connected.dart) ouvre quatre sessions Flutter sur une même API. Il vérifie les autorisations, le calcul du total de 205 DH, le refus d’un retrait prématuré, la remise, les gains du livreur et la publication d’un avis. Il se lance séparément sur **une base de test neuve**. Dans un premier terminal, démarrer un serveur temporaire en mémoire.

```sh
cd backend
PORT=18088 SPRING_DATASOURCE_URL='jdbc:h2:mem:demo;MODE=PostgreSQL;DATABASE_TO_LOWER=TRUE' mvn spring-boot:run
```

Dans un second terminal à la racine du projet, attendre que [le serveur de test](http://127.0.0.1:18088/api/health) soit prêt, puis lancer le scénario. Arrêter ensuite le serveur temporaire avec `Ctrl+C`.

```sh
flutter test --dart-define=TEST_API_BASE=http://127.0.0.1:18088 test/connected.dart
```

## CI et livraison

À chaque push et pour chaque pull request vers `main`, [GitHub Actions](.github/workflows/ci.yml) vérifie le backlog, analyse le code avec Dart et Checkstyle, compile les deux applications et lance les tests. Le scénario à quatre rôles utilise PostgreSQL. La CI contrôle ensuite la supervision et déploie sur un cluster Kubernetes temporaire créé avec kind.

Dans le résumé de l’exécution, télécharger `rapports-<numéro d’exécution>` sous **Artifacts**. L’archive conserve pendant 30 jours le bilan `reports/rapport.md`, les résultats JUnit, la couverture Flutter (LCOV), la couverture Java (JaCoCo) et les rapports d’analyse.

Après validation sur `main` ou `feat/devops-staging`, le pipeline publie l’image testée sur GitHub Container Registry (GHCR) et indique son empreinte dans le résumé. Les exécutions de pull request ne publient aucune image.

<details>
<summary>Relancer avec Compose l’image publiée pour la révision 51dda5e</summary>

Cet [exemple de publication](https://github.com/imranelak1/dar-zaafrane/actions/runs/50538499334) cible Linux x86-64. Si le paquet est privé, s’authentifier auprès de `ghcr.io` avec le droit `read:packages`. Depuis la racine, dans un terminal dédié, exécuter les commandes suivantes.

```sh
./scripts/init-env.sh
export APP_IMAGE=ghcr.io/imranelak1/dar-zaafrane@sha256:566c7af21dc01a7e4bfaadace95fe51efe54f01446e2ef80d08b954021889bde
docker compose pull app
docker compose up -d --no-build --wait
```

</details>

Pour tester Kubernetes sans cluster partagé, suivre les [prérequis de déploiement](docs/deploiement.md) puis lancer `./deploy/staging-local.sh`. Le déploiement automatique sur un environnement durable reste désactivé jusqu’à la configuration des accès et de `STAGING_ENABLED=true` sur le dépôt. Seule la branche `main` peut alors le déclencher.

## Périmètre et crédits

Cette configuration partage des comptes de démonstration connus. Garder le serveur sur un réseau de test. L’application associe chaque adresse à un quartier par mots-clés et anime les trajets précalculés avec OSRM. Elle ne lit aucune position GPS et ne déclenche aucun débit bancaire.

[Photos et licences](assets/dishes/CREDITS.md) · [Identité visuelle](DESIGN.md) · Police Alexandria (OFL) · Cartographie © [contributeurs OpenStreetMap](https://www.openstreetmap.org/copyright) et © CARTO avec `--dart-define=CARTO_KEY=votre_cle`.
