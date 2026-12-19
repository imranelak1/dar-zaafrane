#!/usr/bin/env bash
set -euo pipefail
: "${KUBECONFIG:?Indiquer un fichier kubeconfig dédié au staging.}"
[[ "$KUBECONFIG" = /* && -f "$KUBECONFIG" ]] || { echo "Indiquer le chemin absolu du kubeconfig." >&2; exit 2; }
cd "$(dirname "$0")"
revision=${1:-0}
[[ "$revision" =~ ^[0-9]+$ ]] || { echo "Révision invalide" >&2; exit 2; }
kubectl -n dar-zaafrane-staging rollout undo deployment/app --to-revision="$revision"
kubectl -n dar-zaafrane-staging rollout status deployment/app --timeout=270s
./smoke.sh
