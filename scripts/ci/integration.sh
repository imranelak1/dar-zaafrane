#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
: "${APP_IMAGE:?}"
[[ "${GITHUB_ACTIONS:-}" == true ]] || exit 2
export COMPOSE_PROJECT_NAME="dz-ci-$GITHUB_RUN_ID-$GITHUB_RUN_ATTEMPT"
export POSTGRES_ADMIN_PASSWORD POSTGRES_PASSWORD JWT_SECRET GF_SECURITY_ADMIN_PASSWORD
POSTGRES_ADMIN_PASSWORD=$(openssl rand -hex 28)
POSTGRES_PASSWORD=$(openssl rand -hex 24)
JWT_SECRET=$(openssl rand -hex 32)
GF_SECURITY_ADMIN_PASSWORD=$(openssl rand -hex 20)
for secret in "$POSTGRES_ADMIN_PASSWORD" "$POSTGRES_PASSWORD" "$JWT_SECRET" "$GF_SECURITY_ADMIN_PASSWORD"; do
  echo "::add-mask::$secret"
done
docker compose config --quiet
cleanup() {
  if [[ "$?" != 0 ]]; then
    docker compose ps -a
    docker compose logs --tail 20 app postgres prometheus grafana alloy loki
  fi
  docker compose down -v --remove-orphans
}
trap cleanup EXIT
docker compose up -d --no-build --wait --wait-timeout 180 app
curl -fsS http://127.0.0.1:8080/api/health | jq -e '.status == "UP"'
curl -fsS http://127.0.0.1:8080/ | grep -q '<title>Dar Zaafrane</title>'
flutter test --no-pub --no-dds --machine --dart-define=TEST_API_BASE=http://127.0.0.1:8080 test/connected.dart | tee reports/integration.jsonl
docker compose up -d --no-build --wait --wait-timeout 180
./monitoring/check.sh
