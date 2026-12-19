#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
set -C
if [[ -e .env || -L .env ]]; then
  echo ".env existe déjà. Secrets conservés."
  exit 0
fi
db=$(openssl rand -hex 24)
jwt=$(openssl rand -hex 32)
grafana=$(openssl rand -hex 20)
printf 'POSTGRES_PASSWORD=%s\nJWT_SECRET=%s\nGF_SECURITY_ADMIN_PASSWORD=%s\n' "$db" "$jwt" "$grafana" > .env
echo "Secrets créés dans .env (usage local). Conservez-les avec les volumes."
