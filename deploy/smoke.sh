#!/usr/bin/env bash
# Le tunnel appartient uniquement à ce contrôle. Aucun port fixe sur le runner.
set -euo pipefail
: "${KUBECONFIG:?Indiquer un fichier kubeconfig dédié au staging.}"
umask 077
tmp=$(mktemp -d)
kubectl -n dar-zaafrane-staging port-forward --address 127.0.0.1 service/app :8080 > "$tmp/tunnel" 2>&1 &
process=$!
cleanup() {
  kill "$process" 2>/dev/null || true
  wait "$process" 2>/dev/null || true
  rm -rf "$tmp"
}
trap cleanup EXIT

for _ in {1..45}; do
  if ! kill -0 "$process" 2>/dev/null; then break; fi
  port=$(sed -nE 's/^Forwarding from 127\.0\.0\.1:([0-9]+) -> .*/\1/p' "$tmp/tunnel" | head -1)
  if [[ -n "$port" ]]; then break; fi
  sleep 1
done
if [[ -z "${port:-}" ]]; then
  cat "$tmp/tunnel" >&2
  echo "Impossible de joindre le service app." >&2
  exit 1
fi

base="http://127.0.0.1:$port"
curl -fsS --max-time 12 "$base/api/health" | jq -e '.status == "UP"' >/dev/null
curl -fsS --max-time 12 "$base/" > "$tmp/index.html"
grep -q '<title>Dar Zaafrane</title>' "$tmp/index.html"
curl -fsSI --max-time 12 "$base/main.dart.js" >/dev/null
http_status() { curl -sS -o /dev/null -w '%{http_code}' --max-time 12 "$base$1"; }
[[ "$(http_status /api/state)" == 401 ]]
[[ "$(http_status /actuator/prometheus)" =~ ^(401|403|404)$ ]]
echo "Interface Flutter, API, accès privé et isolation des métriques vérifiés."
