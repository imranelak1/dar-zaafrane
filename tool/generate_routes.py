"""Précalcule les itinéraires de la démo (vélo, OSRM / OpenStreetMap).

Usage : python3 tool/generate_routes.py > lib/data/routes.dart
Un seul passage suffit : l'application n'appelle aucun service de routage.
"""
import json
import math
import sys
import subprocess
import time

# Points de départ approximatifs ; OSRM les recale sur la voie la plus proche.
RESTAURANTS = {
    'riad': (31.63045, -7.99343),      # rue Dar El Bacha, Mouassine (Médina)
    'beyrouth': (31.63563, -8.01148),  # rue de la Liberté, Guéliz
    'anatolia': (31.62562, -8.00369),  # avenue Echouhada, Hivernage
    'sfax': (31.64500, -8.01450),      # rue Tensift, Semlalia
    'andalous': (31.62245, -7.98990),  # rue Bab Agnaou (Médina)
    'kalimera': (31.63097, -8.01273),  # avenue Hassan II, Guéliz
    'atlas': (31.64124, -8.00209),     # rue Yves Saint Laurent, Majorelle
}
DESTINATIONS = [
    ('Majorelle', (31.64173, -7.99632)),  # avenue Yacoub El Mansour
    ('Médina', (31.62738, -7.98485)),     # derb Dabachi
    ('Guéliz', (31.63298, -8.01357)),     # rue de Yougoslavie
    ('Hivernage', (31.62255, -8.00831)),  # rue El Araich
    ('Daoudiate', (31.65385, -7.99389)),
    ('Kasbah', (31.61764, -7.98845)),     # derb Oualidine
]
URL = ('https://routing.openstreetmap.de/routed-bike/route/v1/driving/'
       '{0[1]},{0[0]};{1[1]},{1[0]}?overview=full&geometries=geojson')


def fetch(a, b):
    for attempt in range(4):
        try:
            raw = subprocess.run(
                ['curl', '-s', '-m', '30', '-A', 'dar-zaafrane-demo/1.0',
                 URL.format(a, b)],
                check=True, capture_output=True).stdout
            data = json.loads(raw)
            if data.get('code') == 'Ok':
                return data
        except Exception as e:  # réseau capricieux : on réessaie
            print(f'// retry {attempt}: {e}', file=sys.stderr)
        time.sleep(2 + attempt * 2)
    raise SystemExit(f'route introuvable {a} -> {b}')


def metres(p, q):
    lat = math.radians((p[0] + q[0]) / 2)
    dx = (q[1] - p[1]) * 111320 * math.cos(lat)
    dy = (q[0] - p[0]) * 110540
    return math.hypot(dx, dy)


def seg_dist(p, a, b):
    lat = math.radians(a[0])
    ax, ay = a[1] * 111320 * math.cos(lat), a[0] * 110540
    bx, by = b[1] * 111320 * math.cos(lat), b[0] * 110540
    px, py = p[1] * 111320 * math.cos(lat), p[0] * 110540
    dx, dy = bx - ax, by - ay
    if dx == dy == 0:
        return math.hypot(px - ax, py - ay)
    t = max(0, min(1, ((px - ax) * dx + (py - ay) * dy) / (dx * dx + dy * dy)))
    return math.hypot(px - ax - t * dx, py - ay - t * dy)


def simplify(pts, tol=3.0):
    if len(pts) < 3:
        return pts
    i_max, d_max = 0, 0.0
    for i in range(1, len(pts) - 1):
        d = seg_dist(pts[i], pts[0], pts[-1])
        if d > d_max:
            i_max, d_max = i, d
    if d_max <= tol:
        return [pts[0], pts[-1]]
    return simplify(pts[:i_max + 1], tol)[:-1] + simplify(pts[i_max:], tol)


def fmt(p):
    return f'LatLng({p[0]:.5f}, {p[1]:.5f})'


def main():
    snapped_r, snapped_d, legs = {}, {}, {}
    for rid, rp in RESTAURANTS.items():
        for di, (_, dp) in enumerate(DESTINATIONS):
            data = fetch(rp, dp)
            wp = data['waypoints']
            snapped_r[rid] = (wp[0]['location'][1], wp[0]['location'][0])
            snapped_d.setdefault(di, (wp[1]['location'][1], wp[1]['location'][0]))
            pts = [(c[1], c[0]) for c in data['routes'][0]['geometry']['coordinates']]
            pts = [snapped_r[rid]] + pts[1:-1] + [snapped_d[di]]
            legs[(rid, di)] = (round(data['routes'][0]['distance']), simplify(pts))
            time.sleep(1.1)
    out = [
        '// Itinéraires précalculés (vélo, OSRM / OpenStreetMap) entre chaque',
        '// restaurant et chaque quartier livré. Générés par tool/generate_routes.py :',
        '// aucun appel réseau de routage à l’exécution.',
        "import 'package:latlong2/latlong.dart';",
        '',
        '/// Un quartier livré (adresse type d’un client, point de repos des livreurs).',
        'class DeliveryArea {',
        '  const DeliveryArea(this.name, this.position);',
        '  final String name;',
        '  final LatLng position;',
        '}',
        '',
        'const List<DeliveryArea> kAreas = [',
    ]
    for di, (name, _) in enumerate(DESTINATIONS):
        out.append(f"  DeliveryArea('{name}', {fmt(snapped_d[di])}),")
    out += ['];', '', '/// Position de chaque restaurant, recalée sur la voirie.',
            'const Map<String, LatLng> kRestaurantPositions = {']
    for rid in RESTAURANTS:
        out.append(f"  '{rid}': {fmt(snapped_r[rid])},")
    out += ['};', '', '/// Trajet restaurant → quartier, clé `restaurant>quartier`.',
            'const Map<String, List<LatLng>> kLegs = {']
    for (rid, di), (dist, pts) in legs.items():
        out.append(f"  // {rid} → {DESTINATIONS[di][0]} : {dist} m")
        out.append(f"  '{rid}>{di}': [")
        line = '   '
        for p in pts:
            piece = ' ' + fmt(p) + ','
            if len(line) + len(piece) > 78:
                out.append(line)
                line = '   '
            line += piece
        out.append(line)
        out.append('  ],')
    out += ['};', '',
            '/// Livraison : du restaurant vers le quartier du client.',
            'List<LatLng> deliveryLeg(String restaurantId, int area) =>',
            "    kLegs['$restaurantId>$area'] ?? const [];",
            '',
            '/// Approche : du quartier où attend le livreur vers le restaurant.',
            'List<LatLng> approachLeg(int area, String restaurantId) =>',
            '    deliveryLeg(restaurantId, area).reversed.toList();',
            '']
    print('\n'.join(out))


main()
