# Serveur Dar Zaafrane

Ce serveur Spring Boot partage les commandes entre plusieurs instances de Flutter. Un client peut passer une commande dans une fenêtre, un restaurateur l’accepter dans une autre et un livreur la récupérer dans une troisième. Les paiements et les déplacements des livreurs restent simulés.

[Guide du projet](../README.md) · [Scénario à quatre rôles](../README.md#reproduire-une-livraison-à-quatre-rôles) · [Tests avec le client Flutter](../README.md#vérification)

## Démarrage local

La compilation par défaut produit un JAR qui sert uniquement l’API et le WebSocket. Pour servir aussi l’interface Web, suivre les [instructions de compilation du JAR complet](../README.md#reconstruire-les-livrables). Depuis le dossier `backend/`, avec un JDK 17 ou plus récent et Maven, exécuter les commandes suivantes. Maven télécharge les dépendances au premier lancement.

```sh
mvn clean package
java -jar target/dar-zaafrane-1.0.0.jar
```

[Le point de contrôle du serveur](http://127.0.0.1:8080/api/health) doit afficher `{"status":"UP"}`. Le serveur écoute par défaut sur la boucle locale. Il crée une base H2 dans le dossier `data/` du répertoire de lancement. Les données y restent après redémarrage. Un second serveur ne doit pas ouvrir le même fichier au même moment.

Dans un autre terminal, depuis la racine du projet Flutter, lancer le client avec cette adresse de serveur.

```sh
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

Pour le débogage sur un émulateur Android standard, remplacer `127.0.0.1` par `10.0.2.2`. Pour [l’APK de démonstration](../README.md#apk-android) sur un émulateur ou un téléphone en débogage USB, `adb reverse tcp:8080 tcp:8080` permet de garder `127.0.0.1` en mode « Serveur ». La valeur de `API_BASE_URL` exclut le suffixe `/api`. Pour une compilation Android de diffusion connectée à un serveur externe, renseigner une URL HTTPS.

## Démonstration à plusieurs rôles

Le serveur initialise quatre comptes fictifs dans une base vierge. Leur mot de passe commun est `demo1234`. Utiliser uniquement des données de démonstration.

| E-mail | Rôle | Exercice |
|---|---|---|
| `client@demo.fr` | Client | Commander au Riad Zaafrane et ouvrir le suivi. |
| `resto@demo.fr` | Restaurateur | Accepter la nouvelle commande du Riad, puis signaler qu’elle est prête. |
| `livreur@demo.fr` | Livreur | Se mettre en ligne avant l’acceptation de la commande pour recevoir une offre. |
| `ops@demo.fr` | Opérations | Observer les déplacements des livreurs et déclencher une vague de commandes. |

La connexion restitue `token` et `user`. Flutter conserve le jeton en mémoire et le présente dans l’en-tête `Authorization: Bearer <jeton>`. Le profil public du compte ne contient jamais de mot de passe ni de hachage. Un changement de mot de passe invalide les jetons antérieurs et renvoie un nouveau jeton. La durée de validité prévue est de douze heures.

## Utiliser PostgreSQL

Le fichier [compose.yaml](compose.yaml) lance PostgreSQL 16 et conserve ses données dans un volume nommé. Arrêter le serveur Java local, puis se placer dans `backend/`. Une fois le volume créé, réutiliser le même mot de passe lors des redémarrages.

Dans un terminal Bash ou Zsh, saisir un mot de passe privé à l’invite. La saisie est masquée. Les variables restent disponibles dans ce terminal.

```sh
printf 'Mot de passe de PostgreSQL > '
read -rs POSTGRES_PASSWORD
printf '\n'
export POSTGRES_PASSWORD
docker compose up -d --wait postgres
export SPRING_DATASOURCE_URL="jdbc:postgresql://127.0.0.1:${POSTGRES_PORT:-5432}/dar_zaafrane"
export SPRING_DATASOURCE_USERNAME=dar_zaafrane
export SPRING_DATASOURCE_PASSWORD="$POSTGRES_PASSWORD"
mvn spring-boot:run
```

Pour servir le Web avec un JAR complet déjà compilé, remplacer la dernière ligne par `java -jar target/dar-zaafrane-1.0.0.jar`. La base PostgreSQL et le fichier H2 sont indépendants. Le changement de connexion ne copie aucune donnée. Après arrêt du serveur, `docker compose down` arrête PostgreSQL en conservant le volume. Un nouveau terminal sans les trois variables `SPRING_DATASOURCE_*` permet de revenir à H2.

## Réglages

| Variable | Comportement |
|---|---|
| `PORT` | Port d’écoute de l’API et du WebSocket, 8080 par défaut. |
| `SERVER_ADDRESS` | Adresse de l’interface réseau, `127.0.0.1` par défaut. |
| `CORS_ORIGINS` | Origines Web autorisées, séparées par des virgules. Par défaut, HTTP et HTTPS sur localhost ou 127.0.0.1 à tous les ports. |
| `JWT_SECRET` | Clé privée aléatoire d’au moins 32 octets. En son absence, le serveur génère une nouvelle clé à chaque démarrage et les utilisateurs se reconnectent. |
| `DAR_DEMO` | La valeur `false` désactive la création des quatre comptes au premier démarrage. Les comptes déjà créés restent en base. |
| `POSTGRES_PORT` | Port local exposé par Docker Compose. La valeur par défaut est 5432. |

Le serveur est prévu pour une démonstration locale. Les comptes partagés ont des mots de passe connus. Ne pas exposer cette configuration sur un réseau public.

## API et synchronisation

| Méthode et route | Accès et usage |
|---|---|
| `GET /api/health` | Public, disponibilité du processus. |
| `POST /api/auth/register` | Public, crée un client avec `name`, `email` et `password`. |
| `POST /api/auth/login` | Public, vérifie `email` et `password`. |
| `GET /api/me`, `PATCH /api/me` | Lit ou modifie le profil connecté. Les champs modifiables sont `name`, `email`, `phone` et `address`. |
| `POST /api/me/password` | Vérifie `current`, enregistre `next` et renouvelle la session. |
| `GET /api/state` | Retourne les données visibles pour l’utilisateur connecté. |
| `POST /api/orders`, `POST /api/reviews` | Client, commande ou avis sur un plat livré. |
| `POST /api/orders/{id}/{action}` | Restaurant pour `accept` et `ready`. Livreur pour `claim`, `decline`, `pickup` et `deliver`. |
| `POST /api/restaurant` | Restaurateur, ouverture ou préparation automatique. |
| `PUT /api/dishes`, `PUT /api/promos` | Restaurateur, ajout ou modification dans son établissement. |
| `DELETE /api/dishes/{id}`, `DELETE /api/promos/{code}` | Restaurateur, suppression dans son établissement. |
| `POST /api/courier/online` | Livreur, modification de la disponibilité. |
| `POST /api/rush` | Opérations, création de commandes de démonstration. |

Le canal public `ws://127.0.0.1:8080/ws` diffuse uniquement le texte `refresh` après validation des modifications de la place de marché. Chaque client relit alors `GET /api/state` avec son propre jeton. Une relecture périodique toutes les cinq secondes permet de récupérer un événement manqué.

Le serveur enregistre les comptes dans `dz_accounts`. [Accounts.java](src/main/java/ma/darzaafrane/Accounts.java) initialise les quatre comptes si la table est vide et que `DAR_DEMO` est activé. À la première initialisation, [MarketStore.java](src/main/java/ma/darzaafrane/MarketStore.java) charge les restaurants, plats, avis, promotions, commandes, livreurs et distances du fichier [market.json](src/main/resources/market.json). Pour régénérer ce fichier après une modification des données Flutter, lancer `dart run tool/export_market.dart` à la racine du dépôt et recompiler le serveur. Les bases déjà initialisées conservent leurs données.

Les données de la place de marché occupent une ligne JSON de `market_state`. Le verrouillage de cette ligne pendant chaque transaction évite d’attribuer la même course à deux livreurs. Cette organisation sérialise aussi les écritures de toutes les commandes. La simulation doit être lancée sur une seule instance du serveur.

## Vérification

`mvn test` lance les tests MockMvc de `ApiTest.java` sur une base H2 en mémoire. Ils traversent la chaîne Spring Security et vérifient les autorisations, la mise à jour du profil, le renouvellement du jeton, la politique CORS et le contrôle serveur du panier. Ils ne touchent ni au fichier H2 de démonstration ni à PostgreSQL.
