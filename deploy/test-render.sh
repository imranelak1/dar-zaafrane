#!/usr/bin/env bash
# Vérifications locales, sans connexion au serveur Kubernetes.
set -euo pipefail
cd "$(dirname "$0")"
kubectl kustomize k8s >/dev/null
tag="ghcr.io/imranelak1/dar-zaafrane:sha-abc1234"
digest="ghcr.io/imranelak1/dar-zaafrane@sha256:$(printf '%064d' 1)"
for image in "$tag" "$digest"; do
  for demo in true false; do
    for private in true false; do
      output=$(DAR_DEMO="$demo" USE_GHCR_SECRET="$private" ./render.sh "$image")
      grep -Fq "image: $image" <<< "$output"
      grep -A1 'name: DAR_DEMO' <<< "$output" | grep -Fq "value: \"$demo\""
      grep -q 'type: Recreate' <<< "$output"
      grep -q 'replicas: 1' <<< "$output"
      if [[ "$private" == true ]]; then
        grep -q 'name: ghcr-reader' <<< "$output"
      elif grep -q 'imagePullSecrets' <<< "$output"; then
        exit 1
      fi
    done
  done
done
for image in app app:latest app@sha256:abc; do
  if ./render.sh "$image" >/dev/null 2>&1; then
    echo "Référence non versionnée ou invalide acceptée $image" >&2
    exit 1
  fi
done
echo "Manifestes Kubernetes vérifiés pour les registres public et privé."
