#!/usr/bin/env bash
# Déploiement sur l'espace de staging provisionné par Terraform.
set -euo pipefail
image=${1:?Utilisation : deploy/deploy.sh IMAGE}
: "${KUBECONFIG:?Indiquer un fichier kubeconfig dédié au staging.}"
[[ "$KUBECONFIG" = /* && -f "$KUBECONFIG" ]] || { echo "Indiquer le chemin absolu du kubeconfig." >&2; exit 2; }
cd "$(dirname "$0")"
ns=dar-zaafrane-staging
k() { kubectl --namespace "$ns" "$@"; }
fail() { echo "$*" >&2; exit 1; }

umask 077
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
echo "Contexte $(kubectl config current-context), espace $ns"
if [[ -n "${GHCR_USERNAME:-}" || -n "${GHCR_TOKEN:-}" ]]; then
  [[ -n "${GHCR_USERNAME:-}" && -n "${GHCR_TOKEN:-}" ]] || fail "Renseigner les deux paramètres GHCR."
  # L'authentification ne passe ni dans les arguments du processus ni dans Git.
  jq -nc '{auths:{"ghcr.io":{auth:((env.GHCR_USERNAME+":"+env.GHCR_TOKEN)|@base64)}}}' > "$scratch/registry"
  k create secret generic ghcr-reader --from-file=".dockerconfigjson=$scratch/registry" \
    --type=kubernetes.io/dockerconfigjson --dry-run=client -o yaml |
    k apply --server-side --field-manager=dar-registry -f -
  unset GHCR_TOKEN
fi
pull=false
registry=$(k get secret ghcr-reader --ignore-not-found -o name)
if [[ -n "$registry" ]]; then pull=true; fi
USE_GHCR_SECRET="$pull" ./render.sh "$image" > "$scratch/app.yaml"

# Les identifiants de PostgreSQL doivent rester cohérents avec le volume existant.
existing=$(k get secret dar-credentials --ignore-not-found -o name)
if [[ -z "$existing" ]]; then
  previous_data=$(k get pvc data-postgres-0 --ignore-not-found -o name)
  [[ -z "$previous_data" ]] || fail "Volume existant sans Secret. Restaurer les identifiants d'origine."
  : "${POSTGRES_PASSWORD:?Fournir le mot de passe applicatif au premier déploiement.}"
  : "${JWT_SECRET:?Fournir une clé JWT au premier déploiement.}"
  [[ ${#JWT_SECRET} -ge 32 ]] || fail "JWT_SECRET trop court (32 caractères minimum)."
  printf '%s' "$POSTGRES_PASSWORD" > "$scratch/db-password"
  printf '%s' "$JWT_SECRET" > "$scratch/jwt-secret"
  admin_password=$(openssl rand -hex 32)
  printf '%s' "$admin_password" > "$scratch/admin-password"
  unset admin_password
  k create secret generic dar-credentials \
    --from-file="$scratch/db-password" --from-file="$scratch/jwt-secret" --from-file="$scratch/admin-password"
fi
unset POSTGRES_PASSWORD JWT_SECRET

k apply -f k8s/postgres.yaml
k rollout status statefulset/postgres --timeout=240s
k apply -f k8s/service.yaml
revision=$(k get deployment app --ignore-not-found -o 'jsonpath={.metadata.annotations.deployment\.kubernetes\.io/revision}')
k apply -f "$scratch/app.yaml"
if k rollout status deployment/app --timeout=270s && ./smoke.sh; then
  echo "Déploiement validé pour $image"
  exit 0
fi

echo "Échec de validation de l'application." >&2
current=$(k get deployment app -o 'jsonpath={.metadata.annotations.deployment\.kubernetes\.io/revision}')
if [[ -n "$revision" && "$revision" != "$current" ]]; then
  echo "Restauration de la révision $revision." >&2
  ./rollback.sh "$revision"
else
  echo "Aucune révision précédente distincte à restaurer." >&2
fi
exit 1
