# Déployer Dar Zaafrane sur Kubernetes

Le déploiement démarre deux pods dans l’espace `dar-zaafrane-staging`. Le premier sert Flutter Web, l’API et le WebSocket depuis la même image. Le second héberge PostgreSQL 16 sur un volume persistant. Pour utiliser la pile sur un poste avec Docker Compose, suivre le [README](../README.md).

| Élément | Rôle |
| --- | --- |
| [Terraform](../infra/main.tf) | Crée l’espace de noms, ses quotas et ses règles réseau dans un cluster existant. |
| [Accès de déploiement](../infra/rbac.tf) | Crée le compte `dar-deployer` et limite ses autorisations à cet espace. |
| [PostgreSQL](../deploy/k8s/postgres.yaml) | Utilise un StatefulSet, un service interne et un volume de 2 Gio en lecture et écriture sur un seul nœud. |
| [Application](../deploy/k8s/app.yaml) | Exécute une instance non privilégiée, avec système de fichiers racine en lecture seule. |
| [Service](../deploy/k8s/service.yaml) | Expose le port HTTP 8080 dans le cluster. L’interface de gestion 9091 reste distincte. |

Le déploiement utilise `Recreate` pour garantir une seule horloge de simulation. Un changement d’image implique une courte interruption. Les sessions WebSocket se reconnectent après le redémarrage.

## Créer le staging local

Le [script de démarrage](../deploy/staging-local.sh) crée un cluster kind nommé `dar-lab` dans Docker. Sur un poste de développement, le cluster reste disponible après le test. Sur GitHub Actions, [la CI](../scripts/ci/cluster.sh) exécute le même script, provoque un redémarrage contrôlé, restaure la première révision puis détruit le cluster du runner.

Installer Bash, Docker, kind, kubectl avec Kustomize, Terraform 1.x (1.6 minimum), OpenSSL, jq et curl. La CI utilise kind 0.30.0 et Terraform 1.12.2. Depuis la racine du dépôt, lancer les commandes suivantes.

```bash
./deploy/staging-local.sh
export KUBECONFIG="$PWD/.staging/kubeconfig"
./deploy/smoke.sh
```

Sans variable `APP_IMAGE`, le script compile l’image à partir du code source. Pour réutiliser une image déjà présente dans Docker, exécuter par exemple `APP_IMAGE=dar-zaafrane:sha-$(git rev-parse HEAD) ./deploy/staging-local.sh` après l’avoir construite sous ce nom. Utiliser un tag distinct à chaque nouvelle version pour déclencher la mise à jour du pod.

Le script isole le fichier de connexion et l’état Terraform dans `.staging/`, exclu de Git. Il vérifie l’identité du nœud Docker et l’adresse de son API locale avant d’appliquer Terraform. Un second plan doit indiquer zéro modification. Les comptes de démo sont actifs. Les identifiants SQL et la clé de signature sont générés à la première installation, puis conservés dans le cluster avec les données. Ne jamais partager le répertoire `.staging/`.

Le [contrôle HTTP](../deploy/smoke.sh) vérifie l’interface Flutter, son JavaScript, la santé de l’API, le refus des accès anonymes à `/api/state` et l’isolation des métriques. Son tunnel temporaire se ferme à la fin du contrôle.

Pour conserver les données, arrêter uniquement le tunnel avec `Ctrl+C`. La commande `KUBECONFIG="$PWD/.staging/kubeconfig" kind delete cluster --name dar-lab` détruit le laboratoire **et ses données**. Après suppression volontaire, mettre de côté l’ancien dossier `.staging/` avant une nouvelle installation. Si Docker est simplement arrêté, le relancer sans déplacer ce dossier.

## Accéder à l’application

Sur un poste autorisé, vérifier le contexte puis conserver le tunnel ouvert.

```bash
kubectl config current-context
kubectl -n dar-zaafrane-staging get pods,svc,pvc
kubectl -n dar-zaafrane-staging port-forward --address 127.0.0.1 svc/app 18080:8080
```

Ouvrir [Dar Zaafrane](http://127.0.0.1:18080/) dans plusieurs onglets. Le [contrôle de disponibilité](http://127.0.0.1:18080/api/health) doit répondre `{"status":"UP"}`. Le port local 18080 laisse disponible le port 8080 du JAR. Pour essayer l’APK en mode **Serveur** par câble USB, exécuter `adb reverse tcp:8080 tcp:18080` dans un autre terminal. Les [comptes de test](../README.md#comptes-de-test) existent uniquement si les données de démonstration ont été initialisées.

Le tunnel s’arrête lorsque son pod est remplacé. Le relancer après un déploiement. Les règles réseau nécessitent un module réseau Kubernetes qui les applique. PostgreSQL accepte les connexions du pod applicatif. Le port 9091 autorise le trafic venant de l’espace `monitoring`. La pile de [supervision](observabilite.md) de Compose a son propre réseau. Un Prometheus Kubernetes doit découvrir les pods annotés ou utiliser un collecteur équivalent.

## Préparer un staging durable

L’équipe fournit un cluster, une classe de stockage par défaut avec provisionnement dynamique et un accès Kubernetes. Le cluster doit pouvoir récupérer les images du registre. Le runner doit pouvoir joindre son API. Pour une API accessible uniquement sur réseau privé, utiliser un runner autorisé sur ce réseau.

Avant d’activer le déploiement automatique, un administrateur provisionne l’espace **une fois** dans le cluster choisi avec un fichier de connexion dédié. Utiliser un répertoire de travail et un état Terraform distincts par cluster. Conserver l’état dans un stockage d’équipe protégé et verrouillé. Le backend local de Terraform convient aux essais isolés.

```bash
export KUBECONFIG="$HOME/.kube/dar-staging-admin"
kubectl config current-context
kubectl get storageclass
terraform -chdir=infra init -input=false
terraform -chdir=infra fmt -check
terraform -chdir=infra validate
terraform -chdir=infra plan -var="kubeconfig=$KUBECONFIG" -out=staging.tfplan
terraform -chdir=infra apply staging.tfplan
```

La protection Terraform `prevent_destroy` limite les suppressions accidentelles de cet espace. Elle ne remplace pas les sauvegardes PostgreSQL. Aucun jeton ni mot de passe d’application n’est fourni à Terraform.

Dans GitHub, créer l’environnement `staging`, le réserver aux déploiements issus de `main` et renseigner les secrets suivants. Préférer une identité de déploiement dédiée disposant des droits de `dar-deployer`. Le fichier de connexion doit être autonome, sans chemins vers des fichiers présents uniquement sur le poste. Prévoir le renouvellement des identifiants avant leur expiration.

| Secret de l’environnement | Valeur |
| --- | --- |
| `KUBECONFIG_B64` | Kubeconfig du déploiement encodé en base64. Le traiter comme un secret, même après encodage. |
| `POSTGRES_PASSWORD` | Mot de passe aléatoire du rôle SQL applicatif au premier démarrage. |
| `JWT_SECRET` | Clé aléatoire de signature d’au moins 32 caractères. |
| `GHCR_USERNAME` et `GHCR_TOKEN` | Pour une image privée, compte et jeton ayant le droit de lire le paquet. Omettre les deux si le cluster peut déjà tirer l’image. |

Exemple avec GitHub CLI, à partir du fichier de connexion du compte de déploiement.

```bash
base64 < "$HOME/.kube/dar-staging-deployer" | tr -d '\n' | gh secret set KUBECONFIG_B64 --env staging
openssl rand -hex 24 | tr -d '\n' | gh secret set POSTGRES_PASSWORD --env staging
openssl rand -hex 32 | tr -d '\n' | gh secret set JWT_SECRET --env staging
gh variable set STAGING_ENABLED --body true
```

Activer la variable du dépôt `STAGING_ENABLED=true` après configuration de tous les accès. Le flux GitHub Actions livre alors automatiquement l’image validée lors d’une intégration dans `main`. Sans cluster durable configuré, le contrôle dans kind valide la livraison sur un cluster temporaire. Ce cluster disparaît avec le runner et ne fournit aucune URL permanente.

En staging durable, laisser `DAR_DEMO=false` par défaut. Sur une base vide, seule l’inscription d’un client est alors disponible. Activer les quatre comptes de cours uniquement pour un environnement isolé. Revenir à `false` conserve les comptes déjà créés. L’installation de base ne publie aucun accès Internet direct. Une exposition externe nécessiterait un nom DNS, une terminaison TLS, la prise en charge WebSocket et une adaptation de `CORS_ORIGINS`.

## Livrer et revenir en arrière

Pour une livraison manuelle, exporter le chemin absolu de `KUBECONFIG`, les deux secrets applicatifs au premier déploiement et, si nécessaire, les deux paramètres du registre. Affecter à `IMAGE` la référence immuable issue de la publication GHCR, idéalement avec son empreinte `@sha256`. Puis lancer `./deploy/deploy.sh "$IMAGE"`. [Le moteur de rendu](../deploy/render.sh) refuse les tags absents et `latest`.

Le script crée le Secret `dar-credentials` à la première installation. Il génère séparément le mot de passe du compte administrateur PostgreSQL. Les démarrages suivants réutilisent les identifiants du cluster. Modifier les seuls secrets GitHub ne change donc pas le mot de passe d’un volume déjà initialisé. Une rotation demande de modifier le rôle dans PostgreSQL, de mettre à jour le Secret et de redémarrer les pods concernés. Conserver une sauvegarde protégée des données et des identifiants correspondants.

En cas d’échec du démarrage de la nouvelle révision ou du test HTTP, le script tente de restaurer la précédente, s’il en existe une, puis signale un échec au pipeline. Pour diagnostiquer une erreur et relancer une révision précise, consulter l’historique avant d’exécuter le retour arrière.

```bash
kubectl -n dar-zaafrane-staging rollout history deployment/app
kubectl -n dar-zaafrane-staging logs deployment/app --tail=100
kubectl -n dar-zaafrane-staging get events --sort-by=.lastTimestamp
./deploy/rollback.sh
```

Par défaut, [le retour arrière](../deploy/rollback.sh) restaure la dernière révision précédente et rejoue les contrôles HTTP. Il accepte aussi un numéro explicite, par exemple `./deploy/rollback.sh 3`. Les données, le schéma SQL et les secrets restent inchangés. Prévoir une restauration séparée si une migration incompatible change la base.
