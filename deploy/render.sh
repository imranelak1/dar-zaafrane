#!/usr/bin/env bash
# Génère uniquement le Deployment. Aucun accès au cluster et aucun secret en sortie.
set -euo pipefail
cd "$(dirname "$0")"
image=${1:?Utilisation : deploy/render.sh IMAGE}
demo=${DAR_DEMO:-false}
[[ "$demo" == true || "$demo" == false ]] || { echo "DAR_DEMO doit valoir true ou false." >&2; exit 2; }
if [[ ! "$image" =~ ^[a-zA-Z0-9._:/-]+(@sha256:[0-9a-f]{64}|:[a-zA-Z0-9_.-]+)$ || "$image" == *:latest ]]; then
  echo "Indiquer une image avec un tag versionné ou une empreinte sha256." >&2
  exit 2
fi

enable_demo() {
  if [[ "$demo" == true ]]; then
    kubectl set env --local -f - DAR_DEMO=true -o yaml
  else
    cat
  fi
}

pull_secret() {
  if [[ "${USE_GHCR_SECRET:-false}" == true ]]; then
    kubectl patch --local -f - --type merge -o yaml \
      -p '{"spec":{"template":{"spec":{"imagePullSecrets":[{"name":"ghcr-reader"}]}}}}'
  else
    cat
  fi
}
kubectl set image --local -f k8s/app.yaml "app=$image" -o yaml |
  enable_demo |
  pull_secret
