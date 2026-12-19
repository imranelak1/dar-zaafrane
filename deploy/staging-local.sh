#!/usr/bin/env bash
# Déploiement isolé sur Docker. Ce laboratoire reste disponible entre deux lancements.
set -euo pipefail
cd "$(dirname "$0")/.."
fail() { echo "$*" >&2; exit 1; }
for tool in docker kubectl kind terraform openssl jq curl; do
  command -v "$tool" >/dev/null || fail "Outil manquant : $tool"
done
umask 077
name=dar-lab
lab="$PWD/.staging"
export KUBECONFIG="$lab/kubeconfig" KIND_EXPERIMENTAL_PROVIDER=docker
export CHECKPOINT_DISABLE=1
# Ne jamais transmettre au laboratoire les accès d'un registre partagé.
unset GHCR_USERNAME GHCR_TOKEN
docker info >/dev/null
mkdir -p "$lab/infra"
cp infra/*.tf infra/.terraform.lock.hcl "$lab/infra/"
tf() { terraform -chdir="$lab/infra" "$@"; }
terraform -chdir=infra fmt -check -recursive
tf init -input=false -lockfile=readonly
tf validate
./deploy/test-render.sh

if [[ -z "${APP_IMAGE:-}" ]]; then
  APP_IMAGE="dar-zaafrane:lab-$(openssl rand -hex 6)"
  docker build -t "$APP_IMAGE" .
else
  docker image inspect "$APP_IMAGE" >/dev/null
fi
# Vérifier le format de la référence avant toute création de ressources.
DAR_DEMO=true ./deploy/render.sh "$APP_IMAGE" >/dev/null

clusters=$(kind get clusters)
node_id() { docker inspect --type container -f '{{.Id}}' "$name-control-plane"; }
if grep -Fxq "$name" <<< "$clusters"; then
  [[ -f "$lab/node" && -s "$KUBECONFIG" && "$(cat "$lab/node")" == "$(node_id)" ]] ||
    fail "Le cluster $name existe déjà et ne correspond pas à ce laboratoire."
else
  [[ ! -e "$lab/node" && ! -e "$lab/infra/terraform.tfstate" && ! -e "$KUBECONFIG" ]] ||
    fail "Cluster absent. Vérifier le contexte Docker et conserver l'ancien dossier .staging avant de recréer le laboratoire."
  kind create cluster --name "$name" --kubeconfig "$KUBECONFIG" --wait 150s
  node_id > "$lab/node"
fi
[[ "$(kubectl config current-context)" == "kind-$name" ]] || fail "Contexte Kubernetes inattendu."
endpoint=$(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')
[[ "$endpoint" == "https://127.0.0.1:$(docker inspect -f '{{(index (index .NetworkSettings.Ports "6443/tcp") 0).HostPort}}' "$name-control-plane")" ]] ||
  fail "Le point d'accès ne correspond pas au nœud local."
kind load docker-image "$APP_IMAGE" --name "$name"
tf apply -input=false -auto-approve -var="kubeconfig=$KUBECONFIG"
tf plan -input=false -detailed-exitcode -var="kubeconfig=$KUBECONFIG"

export POSTGRES_PASSWORD JWT_SECRET DAR_DEMO=true
POSTGRES_PASSWORD=$(openssl rand -hex 24)
JWT_SECRET=$(openssl rand -hex 32)
if ! ./deploy/deploy.sh "$APP_IMAGE"; then
  kubectl -n dar-zaafrane-staging get pods,pvc,svc
  kubectl -n dar-zaafrane-staging get events --sort-by=.lastTimestamp | tail -25
  exit 1
fi
kubectl -n dar-zaafrane-staging get pods,svc,pvc
echo 'Pour ouvrir http://127.0.0.1:18080/ depuis la racine du dépôt, lancer'
echo 'KUBECONFIG="$PWD/.staging/kubeconfig" kubectl -n dar-zaafrane-staging port-forward --address 127.0.0.1 svc/app 18080:8080'
