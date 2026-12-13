// Outils de géométrie pour la simulation des livreurs sur les trajets.

import 'package:latlong2/latlong.dart';

const Distance _distance = Distance();

/// Distance en mètres entre deux points.
double metresBetween(LatLng a, LatLng b) => _distance(a, b);

/// Longueur d'un trajet, en mètres.
double pathLength(List<LatLng> pts) {
  var total = 0.0;
  for (var i = 0; i < pts.length - 1; i++) {
    total += _distance(pts[i], pts[i + 1]);
  }
  return total;
}

/// Point situé à la fraction [t] (0 à 1) du trajet.
LatLng pointAlong(List<LatLng> pts, double t) {
  if (pts.isEmpty) return const LatLng(0, 0);
  if (t <= 0 || pts.length == 1) return pts.first;
  if (t >= 1) return pts.last;
  var target = pathLength(pts) * t;
  for (var i = 0; i < pts.length - 1; i++) {
    final seg = _distance(pts[i], pts[i + 1]);
    if (target <= seg || i == pts.length - 2) {
      final f = seg == 0 ? 0.0 : (target / seg).clamp(0.0, 1.0);
      final a = pts[i], b = pts[i + 1];
      return LatLng(
        a.latitude + (b.latitude - a.latitude) * f,
        a.longitude + (b.longitude - a.longitude) * f,
      );
    }
    target -= seg;
  }
  return pts.last;
}

/// Ce qui reste à parcourir après la fraction [t] : le point courant puis la suite.
List<LatLng> remainingPath(List<LatLng> pts, double t) {
  if (pts.length < 2 || t <= 0) return pts;
  if (t >= 1) return [pts.last];
  var target = pathLength(pts) * t;
  for (var i = 0; i < pts.length - 1; i++) {
    final seg = _distance(pts[i], pts[i + 1]);
    if (target <= seg) {
      return [pointAlong(pts, t), ...pts.sublist(i + 1)];
    }
    target -= seg;
  }
  return [pts.last];
}
