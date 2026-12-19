#!/bin/sh
# Interroge la pile par le même accès local que le navigateur.
set -eu
cd "$(dirname "$0")/.."
if [ -z "${GF_SECURITY_ADMIN_PASSWORD:-}" ]; then
  GF_SECURITY_ADMIN_PASSWORD=$(docker compose exec -T grafana printenv GF_SECURITY_ADMIN_PASSWORD)
  export GF_SECURITY_ADMIN_PASSWORD
fi
exec python3 - <<'PY'
import base64
import json
import os
import time
import urllib.error
import urllib.parse
import urllib.request

password = os.environ.get('GF_SECURITY_ADMIN_PASSWORD')
if not password:
    raise SystemExit("Le mot de passe Grafana est absent.")
user = os.getenv('GF_SECURITY_ADMIN_USER', 'admin')
auth = base64.b64encode((user + ':' + password).encode()).decode()
base = "http://127.0.0.1:" + str(int(os.getenv('GRAFANA_PORT', '3000')))
proxy = '/api/datasources/proxy/uid/'


def fetch(path, **params):
    url = base + path + ('?' + urllib.parse.urlencode(params) if params else '')
    req = urllib.request.Request(url, headers={'Authorization': 'Basic ' + auth})
    with urllib.request.urlopen(req, timeout=6) as response:
        return json.load(response)


def require(ok, error):
    if not ok:
        raise RuntimeError(error)


def query(expr):
    result = fetch(proxy + 'dz-prometheus/api/v1/query', query=expr)
    require(result.get('status') == 'success', 'PromQL refusé')
    return result['data']['result']


def validate():
    panels = fetch('/api/dashboards/uid/dar-zaafrane')['dashboard']['panels']
    require(len(panels) >= 9, 'Tableau de bord incomplet')
    target = query('up{job="dar-zaafrane"}')
    require(target and target[0]['value'][1] == '1', 'Collecte de l’API indisponible')
    orders = query('dar_orders_total{job="dar-zaafrane"}')
    require({s['metric'].get('source') for s in orders} == {'client', 'simulation'},
            'Compteurs de commandes incomplets')
    if os.getenv('EXPECT_CLIENT_ORDER') == 'true':
        require(any(s['metric']['source'] == 'client' and float(s['value'][1]) >= 1
                    for s in orders), 'La commande client n’a pas été comptée')
        events = fetch(proxy + 'dz-loki/loki/api/v1/query_range',
                       query='{job="dar-zaafrane"} |= "event=orders_created source=client"',
                       limit=1, since='15m')
        require(events['data']['result'], 'Commande client absente des journaux')
    for name in ('dar_websocket_sessions', 'jvm_memory_used_bytes', 'http_server_requests_seconds_bucket'):
        require(query(name + '{job="dar-zaafrane"}'), 'Série absente « ' + name + ' »')
    for panel in panels:
        expr = panel['targets'][0]['expr']
        if panel['type'] == 'logs':
            logs = fetch(proxy + 'dz-loki/loki/api/v1/query_range', query=expr, limit=1, since='24h')
            require(logs['data']['result'], 'Aucun journal Spring reçu par Loki sur 24 h')
        else:
            query(expr)


deadline = time.monotonic() + 150
while True:
    try:
        validate()
        print('Grafana, Prometheus, métriques applicatives et journaux Loki vérifiés.')
        break
    except (OSError, ValueError, KeyError, RuntimeError) as exc:
        if time.monotonic() >= deadline:
            raise SystemExit('Échec de la supervision. ' + str(exc))
        print('En attente de la première collecte. ' + str(exc), flush=True)
        time.sleep(5)
PY
