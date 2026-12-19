# Suivre une commande dans Grafana

Le tableau [Dar Zaafrane · Commandes et API](http://127.0.0.1:3000/d/dar-zaafrane) permet de distinguer une baisse d’activité d’une perte de collecte. Il affiche les commandes reçues par Spring Boot. Les commandes de la démo locale Flutter restent sur le téléphone.

## Lancer la supervision

Depuis la racine du dépôt, avec Docker Compose et Python 3, lancer la pile et vérifier les données.

```sh
./scripts/init-env.sh
docker compose up -d --build --wait
./monitoring/check.sh
```

Le script d’initialisation conserve le fichier `.env` existant. Ouvrir Grafana sur [le port 3000](http://127.0.0.1:3000/), puis saisir l’identifiant `admin` et la valeur locale de `GF_SECURITY_ADMIN_PASSWORD`. Ce mot de passe sert lors de la première création du volume Grafana. Le modifier dans `.env` ne change pas un compte déjà enregistré.

Le contrôle interroge l’API de Grafana toutes les cinq secondes pendant au plus 150 secondes après le démarrage. Il vérifie le tableau, les requêtes PromQL, les séries métier et la présence de journaux de l’application dans Loki sur les dernières 24 heures. Il utilise le mot de passe fourni par l’environnement ou celui du conteneur Grafana. Les premiers débits demandent au moins deux relevés espacés de dix secondes.

La CI lance aussi `EXPECT_CLIENT_ORDER=true ./monitoring/check.sh` après la livraison à 205 DH, sur une pile neuve. Ce contrôle exige une commande client dans Prometheus et son événement de création dans Loki sur les quinze dernières minutes. La CI remplace ensuite le conteneur de l’application et vérifie que l’API retrouve la commande dans PostgreSQL.

## Exercice de démonstration

1. Ouvrir [l’application connectée](http://127.0.0.1:8080/) et le tableau Grafana dans deux onglets. Vérifier que « Collecte de l’API » indique « Active ».
2. Se connecter en tant que client. Une nouvelle session WebSocket apparaît au prochain relevé. Noter le compteur « Commandes clients ».
3. Chez Riad Zaafrane, commander deux tajines d’agneau avec le code `ZAAFRANE30`. Le compteur augmente de un après la validation SQL. Une soumission refusée ne modifie pas cette valeur.
4. Dans un autre onglet, utiliser le compte Opérations pour déclencher une vague. La série `simulation` progresse indépendamment de la série `client`.
5. Dans Grafana, ouvrir Explore, sélectionner Loki et saisir `{job="dar-zaafrane"} |= "event=orders_created"`. Les événements de création contiennent l’origine et le nombre de commandes. Les journaux métier n’incluent ni identifiant de client, ni adresse, ni jeton.

## Lire les neuf panneaux

| Indicateur | Interprétation |
| --- | --- |
| Collecte de l’API | `up{job="dar-zaafrane"}` vaut 1 si le dernier relevé Prometheus a réussi. En cas d’échec, examiner [les cibles](http://127.0.0.1:9090/targets). |
| Sessions WebSocket | `dar_websocket_sessions` compte les connexions simultanées. Plusieurs onglets peuvent appartenir au même compte. |
| Commandes clients | `dar_orders_total{source="client"}` repart de zéro au redémarrage du processus. Les commandes déjà inscrites en base ne sont pas recomptées. |
| Erreurs HTTP 5xx | Part des réponses serveur en échec sur cinq minutes, limitée aux routes de l’API. |
| Commandes validées par origine | Deux compteurs cumulatifs séparent les clients et les vagues de simulation. |
| Trafic HTTP par statut | Requêtes par seconde et par code HTTP sur deux minutes. Le suivi inclut la relecture périodique de l’état. |
| Latence de l’API | Le 95e centile est estimé à partir de l’histogramme Micrometer sur les cinq dernières minutes. |
| Mémoire JVM | Octets utilisés dans le tas et hors du tas. |
| Journaux Spring Boot | Les 200 dernières lignes disponibles sur la période choisie. |

## Trajet des données

- **Métriques** — Spring Boot expose `/actuator/prometheus` et `/actuator/health` sur un port de gestion séparé. Le [collecteur Prometheus](../monitoring/prometheus.yml) lit `app:9091` sur le réseau Compose. Le port 9091 reste interne. Le JAR exécuté seul désactive ce port par défaut. Sur le port applicatif, `/api/health` indique que le processus répond. La santé Actuator tient aussi compte de la base.
- **Journaux** — Spring écrit sur la sortie standard et dans `/var/log/dar-zaafrane/application.log` lorsque Compose définit `LOGGING_FILE_NAME`. Logback limite les archives à sept jours et 100 Mo, avec une rotation à 10 Mo. [Alloy](../monitoring/config.alloy) lit ce volume en lecture seule et conserve sa position dans un volume distinct. [Loki](../monitoring/loki.yaml) conserve les journaux sept jours sur disque.
- **Visualisation** — [Les sources Grafana](../monitoring/grafana/provisioning/datasources/sources.yaml) et [les panneaux](../monitoring/grafana/dashboards/dar-zaafrane.json) sont versionnés. Modifier le JSON dans le dépôt pour conserver une modification du tableau.

Compose limite les interfaces de Grafana, de [Prometheus](http://127.0.0.1:9090/) et de [Loki](http://127.0.0.1:3100/ready) à la boucle locale. Prometheus et Loki n’exigent pas de mot de passe dans cette configuration de démonstration. Conserver ces interfaces sur la machine de test.

Dans Kubernetes, le déploiement annonce la cible Prometheus sur le port de gestion et conserve les journaux sur la sortie standard. La collecte nécessite un collecteur de cluster configuré pour ces pods. Le montage de fichier et le tableau préchargé décrits ici appartiennent à Docker Compose.

## En cas d’absence de données

```sh
docker compose ps
docker compose logs --tail 40 app prometheus alloy loki grafana
docker compose exec -T app curl -fsS http://127.0.0.1:9091/actuator/health
docker compose exec -T app test -s /var/log/dar-zaafrane/application.log
```

Si le service est resté silencieux plus de 24 heures, déclencher une vague puis relancer le contrôle. Pour arrêter les conteneurs en conservant les données, exécuter `docker compose down`.
