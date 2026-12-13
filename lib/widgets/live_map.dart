// Cartes en direct : fond CARTO (net sur écran Retina, avec clé) ou
// OpenStreetMap, restaurants, adresses, livreurs en mouvement et itinéraires.

import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/routes.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/brand.dart';
import '../utils/geo.dart';
import 'zellige.dart';

/// Clé CARTO, passée à la compilation :
/// `flutter run --dart-define=CARTO_KEY=votre_cle` (gratuite, voir README).
const String kCartoKey = String.fromEnvironment('CARTO_KEY');

/// Vrai quand le fond CARTO (net, @2x) est utilisé.
bool get usesCarto => kCartoKey.isNotEmpty;

/// Fond de carte. Avec une clé : CARTO « Voyager » le jour, « Dark Matter » la
/// nuit, en tuiles @2x natives sur écran haute densité. Sans clé (CARTO
/// l'exige depuis septembre 2026) : tuiles OpenStreetMap standard, pour que la
/// carte ne soit jamais vide.
class CartoTiles extends StatelessWidget {
  const CartoTiles({super.key});

  /// Désactivé dans les tests de widgets (pas de réseau).
  static bool enabled = true;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (usesCarto) {
      final style = dark ? 'dark_all' : 'rastertiles/voyager';
      const base = 'https://{s}.basemaps.cartocdn.com';
      return TileLayer(
        urlTemplate: '$base/$style/{z}/{x}/{y}{r}.png?key=$kCartoKey',
        // Si la variante @2x manque, on retombe sur la tuile standard.
        fallbackUrl: '$base/$style/{z}/{x}/{y}.png?key=$kCartoKey',
        subdomains: const ['a', 'b', 'c', 'd'],
        retinaMode: RetinaMode.isHighDensity(context),
        maxNativeZoom: 20,
        userAgentPackageName: 'com.darzaafrane.dar_zaafrane',
      );
    }
    // Repli OpenStreetMap : pas de retinaMode (il quadruplerait les requêtes
    // vers des serveurs bénévoles). En thème sombre, un seul filtre assombrit
    // toute la couche, sans joints entre les tuiles.
    return ColorFiltered(
      colorFilter: dark
          ? const ColorFilter.matrix([
              0.42, 0.12, 0.04, 0, 0, //
              0.10, 0.42, 0.06, 0, 0, //
              0.10, 0.12, 0.52, 0, 8, //
              0, 0, 0, 1, 0,
            ])
          : const ColorFilter.mode(Color(0x00000000), BlendMode.dst),
      child: TileLayer(
        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.darzaafrane.dar_zaafrane',
      ),
    );
  }
}

/// Attribution exigée par OpenStreetMap (et CARTO quand son fond est utilisé).
class MapAttribution extends StatelessWidget {
  const MapAttribution({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomRight,
    child: Container(
      margin: const EdgeInsets.all(6),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .85),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        usesCarto
            ? '© contributeurs OpenStreetMap · © CARTO'
            : '© contributeurs OpenStreetMap',
        style: const TextStyle(fontSize: 11, color: Color(0xFF16193A)),
      ),
    ),
  );
}

Color _readableOn(Color c) =>
    ThemeData.estimateBrightnessForColor(c) == Brightness.dark
    ? Colors.white
    : const Color(0xFF16193A);

const _pinShadow = [
  BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(0, 2)),
];

/// Repère rond avec une icône (adresse, livreur).
class MapPin extends StatelessWidget {
  const MapPin({
    super.key,
    required this.icon,
    required this.color,
    required this.label,
    this.size = 40,
    this.ring = Colors.white,
  });
  final IconData icon;
  final Color color;
  final String label;
  final double size;
  final Color ring;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    child: Semantics(
      label: label,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: ring, width: size > 44 ? 3 : 2.5),
          boxShadow: _pinShadow,
        ),
        child: Icon(icon, color: _readableOn(color), size: size * 0.55),
      ),
    ),
  );
}

/// Restaurant : médaillon étoilé (khatam) à ses initiales.
class RestaurantPin extends StatelessWidget {
  const RestaurantPin({super.key, required this.restaurant, this.size = 42});
  final Restaurant restaurant;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Tooltip(
      message: restaurant.name,
      child: Semantics(
        label: 'Restaurant ${restaurant.name}',
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: brand.shell,
            shape: khatam(
              side: const BorderSide(color: Colors.white, width: 2),
            ),
            shadows: _pinShadow,
          ),
          child: Text(
            restaurant.monogram,
            style: TextStyle(
              color: brand.onShell,
              fontWeight: FontWeight.w800,
              fontSize: size * (restaurant.monogram.length > 1 ? .3 : .38),
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

IconData vehicleIcon(Vehicle v) => switch (v) {
  Vehicle.velo => Icons.pedal_bike,
  Vehicle.scooter => Icons.moped,
  Vehicle.moto => Icons.two_wheeler,
};

/// Suivi d'une commande : restaurant, adresse, itinéraire et livreur.
///
/// Le cadrage suit les étapes : quand un livreur est affecté (parfois depuis
/// l'autre bout de la ville) puis quand il repart vers le client, la carte se
/// recadre sur le trajet en cours.
class DeliveryMap extends StatefulWidget {
  const DeliveryMap({super.key, required this.order});
  final Order order;

  @override
  State<DeliveryMap> createState() => _DeliveryMapState();
}

class _DeliveryMapState extends State<DeliveryMap> {
  final _map = MapController();
  bool _ready = false;

  /// Étape sur laquelle la carte est cadrée.
  String? _framed;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final state = context.watch<AppState>();
    final brand = context.brand;
    final restaurant = state.restaurantById(order.restaurantId);
    final courier = state.courierOf(order);
    final path = state.deliveryPathOf(order);
    final home = kAreas[order.area].position;
    final active = order.status != OrderStatus.livree;
    final courierAt = courier == null ? null : state.courierPosition(courier);

    final lines = <Polyline>[
      Polyline(
        points: path,
        color: brand.shell.withValues(alpha: .28),
        strokeWidth: 6,
      ),
    ];
    if (courier != null && active) {
      switch (courier.phase) {
        case CourierPhase.versRestaurant:
          lines.add(
            Polyline(
              points: remainingPath(state.legOf(courier), courier.progress),
              color: brand.preparation,
              strokeWidth: 4,
              pattern: StrokePattern.dashed(segments: const [10, 8]),
            ),
          );
        case CourierPhase.versClient:
          lines.add(
            Polyline(
              points: remainingPath(path, courier.progress),
              color: brand.shell,
              strokeWidth: 6,
            ),
          );
        default:
          break;
      }
    }

    final approach = active && courier?.phase == CourierPhase.versRestaurant
        ? state.legOf(courier!)
        : const <LatLng>[];
    final fit = [...path, ...approach, ?courierAt];
    final frame = '${courier?.id}|${courier?.phase.name}|$active';
    if (_framed == null) {
      _framed = frame; // cadrage initial
    } else if (_ready && frame != _framed) {
      _framed = frame;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _map.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(fit),
            padding: const EdgeInsets.all(48),
          ),
        );
      });
    }
    final eta = state.etaMinutes(order);
    return Semantics(
      label: active
          ? 'Carte : ${restaurant?.name ?? 'restaurant'} vers ${order.address}. Arrivée estimée dans $eta minutes.'
          : 'Carte : trajet de ${restaurant?.name ?? 'restaurant'} à ${order.address}.',
      child: FlutterMap(
        mapController: _map,
        options: MapOptions(
          onMapReady: () => _ready = true,
          initialCameraFit: CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(fit),
            padding: const EdgeInsets.all(48),
          ),
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
        ),
        children: [
          const CartoTiles(),
          PolylineLayer(polylines: lines),
          MarkerLayer(
            markers: [
              if (restaurant != null)
                Marker(
                  point: restaurant.position,
                  width: 44,
                  height: 44,
                  child: RestaurantPin(restaurant: restaurant),
                ),
              Marker(
                point: home,
                width: 40,
                height: 40,
                child: MapPin(
                  icon: Icons.home_rounded,
                  color: brand.star,
                  label: 'Adresse de livraison',
                ),
              ),
              if (courier != null && courierAt != null && active)
                Marker(
                  point: courierAt,
                  width: 50,
                  height: 50,
                  child: MapPin(
                    icon: vehicleIcon(courier.vehicle),
                    color: brand.accent,
                    ring: brand.shell,
                    size: 50,
                    label: 'Livreur : ${courier.shortName}',
                  ),
                ),
            ],
          ),
          const MapAttribution(),
        ],
      ),
    );
  }
}

/// Toute la ville : restaurants, livreurs et courses en cours (opérations,
/// espace livreur).
class FleetMap extends StatefulWidget {
  const FleetMap({
    super.key,
    this.selectedCourierId,
    this.onCourierTap,
    this.highlightCourierId,
    this.onlyCourierId,
    this.showOffline = false,
  });

  final String? selectedCourierId;
  final ValueChanged<Courier>? onCourierTap;

  /// Espace livreur : on ne montre que ce livreur (et sa course).
  final String? onlyCourierId;

  /// Livreur dessiné en premier plan, en citron (« vous »).
  final String? highlightCourierId;
  final bool showOffline;

  @override
  State<FleetMap> createState() => _FleetMapState();
}

class _FleetMapState extends State<FleetMap> {
  final _map = MapController();
  bool _ready = false;
  String? _framed;

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final brand = context.brand;
    final couriers = state.couriers
        .where(
          (c) => widget.onlyCourierId != null
              ? c.id == widget.onlyCourierId
              : widget.showOffline || c.phase != CourierPhase.horsLigne,
        )
        .toList();
    final shownJobs = {for (final c in couriers) ?c.orderId};
    // Le livreur mis en avant est dessiné en dernier, au-dessus des autres.
    couriers.sort(
      (a, b) => (a.id == widget.highlightCourierId ? 1 : 0).compareTo(
        b.id == widget.highlightCourierId ? 1 : 0,
      ),
    );

    final everything = <LatLng>[
      for (final a in kAreas) a.position,
      for (final r in state.restaurants) r.position,
    ];

    // Espace livreur : pendant une offre ou une course, on cadre son trajet ;
    // sinon toute la ville.
    final me = widget.onlyCourierId == null
        ? null
        : state.courierById(widget.onlyCourierId);
    final job = me == null ? null : (state.jobOf(me) ?? state.offerFor(me));
    final fit = me == null || job == null
        ? everything
        : <LatLng>[
            state.courierPosition(me),
            if (me.phase == CourierPhase.versRestaurant) ...state.legOf(me),
            ?state.restaurantById(job.restaurantId)?.position,
            ...state.deliveryPathOf(job),
          ];
    final frame = '${job?.id}|${me?.phase.name}';
    if (_framed == null) {
      _framed = frame;
    } else if (_ready && frame != _framed) {
      _framed = frame;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _map.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(fit),
            padding: const EdgeInsets.all(40),
          ),
        );
      });
    }

    return FlutterMap(
      mapController: _map,
      options: MapOptions(
        onMapReady: () => _ready = true,
        initialCameraFit: CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(fit),
          padding: const EdgeInsets.all(36),
        ),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        const CartoTiles(),
        PolylineLayer(
          polylines: [
            for (final c in couriers)
              if (c.phase == CourierPhase.versRestaurant ||
                  c.phase == CourierPhase.versClient)
                Polyline(
                  points: remainingPath(state.legOf(c), c.progress),
                  color: brand
                      .courierColor(c.phase)
                      .withValues(
                        alpha:
                            c.id == widget.selectedCourierId ||
                                c.id == widget.highlightCourierId
                            ? 1
                            : .55,
                      ),
                  strokeWidth:
                      c.id == widget.selectedCourierId ||
                          c.id == widget.highlightCourierId
                      ? 5
                      : 3,
                  pattern: c.phase == CourierPhase.versRestaurant
                      ? StrokePattern.dashed(segments: const [8, 6])
                      : const StrokePattern.solid(),
                ),
          ],
        ),
        MarkerLayer(
          markers: [
            for (final o in state.activeOrders)
              if (o.courierId != null && shownJobs.contains(o.id))
                Marker(
                  point: kAreas[o.area].position,
                  width: 14,
                  height: 14,
                  child: Semantics(
                    label: 'Adresse de livraison n° ${o.id}',
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: brand.card,
                        shape: BoxShape.circle,
                        border: Border.all(color: brand.star, width: 3),
                      ),
                    ),
                  ),
                ),
            for (final r in state.restaurants)
              Marker(
                point: r.position,
                width: 36,
                height: 36,
                child: RestaurantPin(restaurant: r, size: 36),
              ),
            for (final c in couriers)
              Marker(
                point: state.courierPosition(c),
                width: c.id == widget.highlightCourierId ? 46 : 38,
                height: c.id == widget.highlightCourierId ? 46 : 38,
                child: GestureDetector(
                  onTap: widget.onCourierTap == null
                      ? null
                      : () => widget.onCourierTap!(c),
                  child: MapPin(
                    icon: vehicleIcon(c.vehicle),
                    color: c.id == widget.highlightCourierId
                        ? brand.accent
                        : brand.courierColor(c.phase),
                    ring: c.id == widget.selectedCourierId
                        ? brand.accent
                        : Colors.white,
                    size: c.id == widget.highlightCourierId ? 46 : 38,
                    label: '${c.shortName} · ${c.phase.label}',
                  ),
                ),
              ),
          ],
        ),
        const MapAttribution(),
      ],
    );
  }
}
