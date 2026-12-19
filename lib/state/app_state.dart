// État global de la plateforme : comptes, restaurants, cartes, avis, commandes,
// codes promo, et la simulation en temps réel (restaurants en pilote
// automatique, répartition des courses, livreurs qui roulent sur de vrais
// itinéraires, commandes d'autres clients). Persisté localement.

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/routes.dart';
import '../data/seed.dart';
import '../data/seed_marketplace.dart';
import '../models/models.dart';
import '../utils/geo.dart';
import 'password.dart';

part 'remote_state.dart';

/// Temps accéléré : une seconde réelle vaut 15 secondes affichées.
const double kTimeScale = 15;

/// Pas de la simulation, en secondes réelles.
const double kTickSeconds = 0.5;

/// Un restaurant en pilote automatique accepte après ce délai (s réelles).
const double kAutoAcceptAfter = 4;

/// Temps laissé au livreur de démo pour accepter une course (s réelles).
const double kOfferWindow = 20;

/// Temps passé sur place avant de repartir (s réelles).
const double kDwellAtRestaurant = 1.5;
const double kDwellAtClient = 2;

/// Commandes simulées actives en même temps, au plus.
const int kMaxBackgroundActive = 4;

class AuthException implements Exception {
  AuthException(this.message, {this.field});
  final String message;

  /// `email`, `password` ou `name` : le champ à mettre en erreur.
  final String? field;
  @override
  String toString() => message;
}

class AppState extends ChangeNotifier {
  AppState._(this._prefs, {required this.traffic, required int seed})
    : _rng = math.Random(seed);

  static const _storageKey = 'dar_zaafrane_v3';
  final SharedPreferences _prefs;

  /// Commandes d'autres clients générées en continu (la ville vit).
  final bool traffic;
  final math.Random _rng;

  late List<AppUser> _users;
  late List<Restaurant> _restaurants;
  late List<Dish> _dishes;
  late List<Review> _reviews;
  late List<Order> _orders;
  late List<PromoCode> _promos;
  late List<Courier> _couriers;
  AppUser? _currentUser;
  int _nextOrderId = 1042;
  Timer? _ticker;
  _Remote? _remote;
  bool get connectedMode => _remote != null;
  String? _demoApi;
  bool _demoTicker = false;
  bool get canSwitchMode => _demoApi != null && _currentUser == null;
  void _updated() => notifyListeners();

  double _trafficCountdown = 3;
  double _sinceSave = 0;

  /// [ticker] : faux dans les tests, qui avancent le temps avec [simulate].
  static Future<AppState> load({
    bool ticker = true,
    bool traffic = true,
    int seed = 7,
    String apiBase = '',
    bool demoModes = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final s = AppState._(prefs, traffic: traffic, seed: seed);
    final api = apiBase.replaceFirst(RegExp(r'/+$'), '');
    if (api.isNotEmpty) {
      if (!demoModes) {
        s._remote = _Remote(api);
        s._emptyMarket();
        return s;
      }
      // L'APK de démonstration démarre systématiquement en mode local.
      s._demoApi = api;
      s._demoTicker = ticker;
    }
    s._restore();
    if (ticker) s._startTicker();
    return s;
  }

  /// Les deux modes ne partagent ni commandes, ni compte, ni minuterie.
  /// Le serveur n'est contacté qu'à la connexion ou à l'inscription.
  void selectDemoMode({required bool online}) {
    if (!canSwitchMode || online == connectedMode) return;
    if (online) {
      _ticker?.cancel();
      _ticker = null;
      _save();
      _remote = _Remote(_demoApi!);
      _emptyMarket();
    } else {
      _remote!.disconnect();
      _remote = null;
      _restore();
      if (_demoTicker) _startTicker();
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Lecture
  // ---------------------------------------------------------------------------

  AppUser? get currentUser => _currentUser;
  List<Restaurant> get restaurants => List.unmodifiable(_restaurants);
  List<Dish> get dishes => List.unmodifiable(_dishes);
  List<PromoCode> get promos => List.unmodifiable(_promos);
  List<Courier> get couriers => List.unmodifiable(_couriers);

  Restaurant? restaurantById(String id) {
    for (final r in _restaurants) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Le restaurant du restaurateur connecté.
  Restaurant? get myRestaurant {
    final id = _currentUser?.restaurantId;
    return id == null ? null : restaurantById(id);
  }

  List<Dish> dishesOf(String restaurantId) =>
      _dishes.where((d) => d.restaurantId == restaurantId).toList();

  List<PromoCode> promosOf(String restaurantId) =>
      _promos.where((p) => p.restaurantId == restaurantId).toList();

  Dish? dishById(String id) {
    for (final d in _dishes) {
      if (d.id == id) return d;
    }
    return null;
  }

  List<Review> reviewsFor(String dishId) =>
      _reviews.where((r) => r.dishId == dishId).toList()
        ..sort((a, b) => b.date.compareTo(a.date));

  double ratingOf(String dishId) {
    final rs = _reviews.where((r) => r.dishId == dishId);
    if (rs.isEmpty) return 0;
    return rs.fold<int>(0, (s, r) => s + r.rating) / rs.length;
  }

  int ratingCountOf(String dishId) =>
      _reviews.where((r) => r.dishId == dishId).length;

  Iterable<Review> _reviewsOfRestaurant(String restaurantId) {
    final ids = {for (final d in dishesOf(restaurantId)) d.id};
    return _reviews.where((r) => ids.contains(r.dishId));
  }

  /// Note d'un restaurant : moyenne des avis laissés sur ses plats.
  double restaurantRating(String restaurantId) {
    final rs = _reviewsOfRestaurant(restaurantId);
    if (rs.isEmpty) return 0;
    return rs.fold<int>(0, (s, r) => s + r.rating) / rs.length;
  }

  int restaurantRatingCount(String restaurantId) =>
      _reviewsOfRestaurant(restaurantId).length;

  List<Order> get allOrders =>
      [..._orders]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  List<Order> get activeOrders => allOrders.where((o) => o.isActive).toList();

  List<Order> ordersOfRestaurant(String restaurantId) =>
      allOrders.where((o) => o.restaurantId == restaurantId).toList();

  List<Order> get myOrders {
    final u = _currentUser;
    if (u == null) return [];
    return allOrders.where((o) => o.userId == u.id).toList();
  }

  Order? get myActiveOrder {
    for (final o in myOrders) {
      if (o.isActive) return o;
    }
    return null;
  }

  Order? orderById(int id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  int get deliveredToday {
    final now = DateTime.now();
    return _orders.where((o) {
      final at = o.history[OrderStatus.livree];
      return at != null &&
          at.year == now.year &&
          at.month == now.month &&
          at.day == now.day;
    }).length;
  }

  Courier? courierById(String? id) {
    if (id == null) return null;
    for (final c in _couriers) {
      if (c.id == id) return c;
    }
    return null;
  }

  Courier? courierOf(Order order) => courierById(order.courierId);

  /// Le livreur du compte connecté (rôle livreur).
  Courier? get myCourier {
    final u = _currentUser;
    if (u == null) return null;
    for (final c in _couriers) {
      if (c.userId == u.id) return c;
    }
    return null;
  }

  /// La course proposée à ce livreur, s'il y en a une.
  Order? offerFor(Courier c) {
    for (final o in _orders) {
      if (o.offeredTo == c.id && o.courierId == null) return o;
    }
    return null;
  }

  /// La course en cours de ce livreur.
  Order? jobOf(Courier c) => c.orderId == null ? null : orderById(c.orderId!);

  List<Order> deliveriesOf(String courierId) => allOrders
      .where((o) => o.courierId == courierId && o.status == OrderStatus.livree)
      .toList();

  /// Le client a-t-il reçu ce plat dans une commande livrée ?
  bool canReview(String dishId) {
    final u = _currentUser;
    if (u == null) return false;
    return myOrders.any(
      (o) =>
          o.status == OrderStatus.livree &&
          o.items.any((i) => i.dishId == dishId),
    );
  }

  Review? myReviewFor(String dishId) {
    final u = _currentUser;
    if (u == null) return null;
    for (final r in _reviews) {
      if (r.dishId == dishId && r.userId == u.id) return r;
    }
    return null;
  }

  /// Le quartier livré pour une adresse saisie (mots-clés, sinon au hasard stable).
  static int areaForAddress(String address) {
    final a = address.toLowerCase();
    for (var i = 0; i < kAreaKeywords.length; i++) {
      if (kAreaKeywords[i].any(a.contains)) return i;
    }
    var h = 0;
    for (final c in a.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return h % kAreas.length;
  }

  /// Quartier de l'utilisateur connecté (pour les délais affichés).
  int get myArea => areaForAddress(_currentUser?.address ?? '');

  // ---------------------------------------------------------------------------
  // Authentification
  // ---------------------------------------------------------------------------

  void signIn(String email, String password) {
    final e = email.trim().toLowerCase();
    final user = _users.where((u) => u.email.toLowerCase() == e).firstOrNull;
    if (user == null) {
      throw AuthException(
        'Aucun compte n’utilise cette adresse e-mail.',
        field: 'email',
      );
    }
    if (user.passwordHash != hashPassword(password)) {
      throw AuthException('Mot de passe incorrect.', field: 'password');
    }
    _currentUser = user;
    _save();
    notifyListeners();
  }

  void signUp({
    required String name,
    required String email,
    required String password,
  }) {
    final e = email.trim().toLowerCase();
    if (_users.any((u) => u.email.toLowerCase() == e)) {
      throw AuthException(
        'Un compte existe déjà avec cette adresse. Connectez-vous.',
        field: 'email',
      );
    }
    final user = AppUser(
      id: 'u-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: e,
      passwordHash: hashPassword(password),
    );
    _users.add(user);
    _currentUser = user;
    _save();
    notifyListeners();
  }

  void signOut() {
    if (connectedMode) {
      _remote!.disconnect();
      _emptyMarket();
      notifyListeners();
      return;
    }
    _currentUser = null;
    _save();
    notifyListeners();
  }

  void updateProfile({
    String? name,
    String? email,
    String? phone,
    String? address,
  }) {
    final u = _currentUser;
    if (u == null) return;
    if (email != null) {
      final e = email.trim().toLowerCase();
      if (_users.any((o) => o.id != u.id && o.email.toLowerCase() == e)) {
        throw AuthException(
          'Cette adresse e-mail est déjà utilisée.',
          field: 'email',
        );
      }
      u.email = e;
    }
    if (name != null) u.name = name.trim();
    if (phone != null) u.phone = phone.trim();
    if (address != null) u.address = address.trim();
    _save();
    notifyListeners();
  }

  void changePassword(String current, String next) {
    final u = _currentUser;
    if (u == null) return;
    if (u.passwordHash != hashPassword(current)) {
      throw AuthException(
        'Le mot de passe actuel est incorrect.',
        field: 'password',
      );
    }
    u.passwordHash = hashPassword(next);
    _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Client : commander
  // ---------------------------------------------------------------------------

  PromoCode? findPromo(String code) {
    final c = code.trim().toUpperCase();
    for (final p in _promos) {
      if (p.code == c) return p;
    }
    return null;
  }

  Order placeOrder({
    required List<CartLine> lines,
    required String address,
    required PaymentMethod payment,
    String? cardLast4,
    PromoCode? promo,
    String note = '',
  }) {
    final u = _currentUser!;
    final r = restaurantById(lines.first.dish.restaurantId)!;
    final subtotal = lines.fold<int>(0, (s, l) => s + l.totalCents);
    final order = Order(
      id: _nextOrderId++,
      userId: u.id,
      customerName: u.name,
      restaurantId: r.id,
      restaurantName: r.name,
      items: [
        for (final l in lines)
          OrderItem(
            dishId: l.dish.id,
            name: l.dish.name,
            unitPriceCents: l.dish.priceCents,
            quantity: l.quantity,
          ),
      ],
      subtotalCents: subtotal,
      deliveryFeeCents: r.deliveryFeeCents,
      discountCents: promo?.discountFor(subtotal) ?? 0,
      promoCode: promo?.code,
      address: address,
      area: areaForAddress(address),
      payment: payment,
      cardLast4: cardLast4,
      note: note,
      createdAt: DateTime.now(),
    );
    _orders.add(order);
    if (address.isNotEmpty && u.address.isEmpty) u.address = address;
    _save();
    notifyListeners();
    return order;
  }

  // ---------------------------------------------------------------------------
  // Restaurant
  // ---------------------------------------------------------------------------

  /// Le restaurant accepte : la préparation commence, un livreur est cherché.
  void acceptOrder(Order order) {
    if (order.status != OrderStatus.recue) return;
    _acceptQuietly(order);
    _save();
    notifyListeners();
  }

  /// La cuisine a terminé : le livreur peut récupérer la commande.
  void markReady(Order order) {
    if (order.status != OrderStatus.enPreparation || order.ready) return;
    order.ready = true;
    order.readyAt = DateTime.now();
    order.prepRemaining = 0;
    _save();
    notifyListeners();
  }

  void setAutoPilot(Restaurant r, bool value) {
    r.autoPilot = value;
    _save();
    notifyListeners();
  }

  void setRestaurantOpen(Restaurant r, bool value) {
    r.open = value;
    _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Livreur de démo
  // ---------------------------------------------------------------------------

  void setOnline(bool online) {
    final c = myCourier;
    if (c == null || c.phase.busy) return;
    c.phase = online ? CourierPhase.disponible : CourierPhase.horsLigne;
    // Démo : une course arrive vite quand le livreur passe en ligne.
    if (online) _trafficCountdown = 1.5;
    if (!online) {
      final offer = offerFor(c);
      if (offer != null) offer.offeredTo = null;
    }
    _save();
    notifyListeners();
  }

  void acceptOffer(Order order) {
    final c = myCourier;
    if (c == null || order.offeredTo != c.id || order.courierId != null) {
      return;
    }
    _assign(order, c);
    _save();
    notifyListeners();
  }

  void declineOffer(Order order) {
    final c = myCourier;
    if (c == null || order.offeredTo != c.id) return;
    order.declinedBy.add(c.id);
    order.offeredTo = null;
    order.offerRemaining = 0;
    _save();
    notifyListeners();
  }

  /// Au restaurant, commande en main.
  void confirmPickup(Order order) {
    final c = courierOf(order);
    if (c == null || c.phase != CourierPhase.auRestaurant || !order.ready) {
      return;
    }
    _pickup(order, c);
    _save();
    notifyListeners();
  }

  /// Remise au client.
  void confirmDelivery(Order order) {
    final c = courierOf(order);
    if (c == null || c.phase != CourierPhase.chezClient) return;
    _deliver(order, c);
    _save();
    notifyListeners();
  }

  /// Ce que touche le livreur pour une course : 11 DH + 2,50 DH par km,
  /// arrondi au dirham.
  int payoutFor(Order order) =>
      (11 + _deliveryLength(order) / 1000 * 2.5).round() * 100;

  // ---------------------------------------------------------------------------
  // Opérations
  // ---------------------------------------------------------------------------

  /// Démo : plusieurs commandes d'un coup, dans des restaurants différents.
  int spawnRush([int count = 4]) {
    final candidates = _trafficRestaurants()..shuffle(_rng);
    var n = 0;
    for (final r in candidates.take(count)) {
      if (_spawnBackground(at: r) != null) n++;
    }
    _save();
    notifyListeners();
    return n;
  }

  // ---------------------------------------------------------------------------
  // Avis
  // ---------------------------------------------------------------------------

  void submitReview({
    required String dishId,
    required int rating,
    required String comment,
    int? orderId,
  }) {
    final u = _currentUser!;
    _reviews.removeWhere((r) => r.dishId == dishId && r.userId == u.id);
    _reviews.add(
      Review(
        id: 'r-${DateTime.now().microsecondsSinceEpoch}',
        dishId: dishId,
        userId: u.id,
        userName: u.name.split(' ').first,
        rating: rating,
        comment: comment.trim(),
        date: DateTime.now(),
        orderId: orderId,
      ),
    );
    _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Back-office : plats et codes promo
  // ---------------------------------------------------------------------------

  void saveDish(Dish dish) {
    final i = _dishes.indexWhere((d) => d.id == dish.id);
    if (i == -1) {
      _dishes.add(dish);
    } else {
      _dishes[i] = dish;
    }
    _save();
    notifyListeners();
  }

  void deleteDish(Dish dish) {
    _dishes.removeWhere((d) => d.id == dish.id);
    _save();
    notifyListeners();
  }

  void restoreDish(Dish dish, int index) {
    _dishes.insert(index.clamp(0, _dishes.length), dish);
    _save();
    notifyListeners();
  }

  int indexOfDish(Dish dish) => _dishes.indexWhere((d) => d.id == dish.id);

  void toggleDishAvailability(Dish dish) {
    dish.available = !dish.available;
    _save();
    notifyListeners();
  }

  void savePromo(PromoCode promo) {
    final i = _promos.indexWhere((p) => p.code == promo.code);
    if (i == -1) {
      _promos.add(promo);
    } else {
      _promos[i] = promo;
    }
    _save();
    notifyListeners();
  }

  void togglePromo(PromoCode promo) {
    promo.active = !promo.active;
    _save();
    notifyListeners();
  }

  void deletePromo(PromoCode promo) {
    _promos.removeWhere((p) => p.code == promo.code);
    _save();
    notifyListeners();
  }

  /// Remet la démo dans son état initial (utile avant une soutenance).
  Future<void> resetDemo() async {
    final keepUser = _currentUser?.email;
    _seed();
    _currentUser = keepUser == null
        ? null
        : _users.where((u) => u.email == keepUser).firstOrNull;
    _save();
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Carte et délais
  // ---------------------------------------------------------------------------

  final Map<String, List<LatLng>> _legCache = {};
  final Map<String, double> _lengthCache = {};

  List<LatLng> _delivery(String restaurantId, int area) =>
      _legCache.putIfAbsent(
        '$restaurantId>$area',
        () => deliveryLeg(restaurantId, area),
      );

  List<LatLng> _approach(int area, String restaurantId) =>
      _legCache.putIfAbsent(
        '$area>$restaurantId',
        () => approachLeg(area, restaurantId),
      );

  double _length(String key, List<LatLng> pts) =>
      _lengthCache.putIfAbsent(key, () => pathLength(pts));

  double _deliveryLength(Order o) =>
      _length('${o.restaurantId}>${o.area}', _delivery(o.restaurantId, o.area));

  /// Le trajet que suit le livreur en ce moment (vide s'il attend).
  List<LatLng> legOf(Courier c) {
    final o = jobOf(c);
    if (o == null) return const [];
    return switch (c.phase) {
      CourierPhase.versRestaurant ||
      CourierPhase.auRestaurant => _approach(c.area, o.restaurantId),
      CourierPhase.versClient ||
      CourierPhase.chezClient => _delivery(o.restaurantId, o.area),
      _ => const [],
    };
  }

  /// Itinéraire restaurant → client d'une commande.
  List<LatLng> deliveryPathOf(Order o) => _delivery(o.restaurantId, o.area);

  LatLng courierPosition(Courier c) {
    final o = jobOf(c);
    switch (c.phase) {
      case CourierPhase.horsLigne:
      case CourierPhase.disponible:
        // Les livreurs qui attendent dans un même quartier ne se superposent pas.
        final base = kAreas[c.area].position;
        final a = _couriers.indexOf(c) * 2.4;
        return LatLng(
          base.latitude + 0.00035 * math.sin(a),
          base.longitude + 0.0005 * math.cos(a),
        );
      case CourierPhase.versRestaurant:
        return pointAlong(legOf(c), c.progress);
      case CourierPhase.auRestaurant:
        return restaurantById(o!.restaurantId)!.position;
      case CourierPhase.versClient:
        return pointAlong(legOf(c), c.progress);
      case CourierPhase.chezClient:
        return kAreas[o!.area].position;
    }
  }

  double prepSecondsOf(Restaurant? r) =>
      (r?.prepMinutes ?? 10) * 60 / kTimeScale;

  /// Secondes réelles avant que le livreur soit au restaurant.
  double _secondsToRestaurant(Order o, Courier? c) {
    if (c == null) return 20; // recherche d'un livreur + trajet moyen
    if (c.phase != CourierPhase.versRestaurant) return 0;
    final key = '${c.area}>${o.restaurantId}';
    return (1 - c.progress) *
        _length(key, _approach(c.area, o.restaurantId)) /
        c.vehicle.simSpeed;
  }

  /// Secondes réelles avant la livraison.
  double secondsLeft(Order o) {
    final c = courierOf(o);
    final speed = (c?.vehicle ?? Vehicle.scooter).simSpeed;
    final delivery = _deliveryLength(o) / speed;
    final r = restaurantById(o.restaurantId);
    switch (o.status) {
      case OrderStatus.recue:
        final accept = (r?.autoPilot ?? true)
            ? math.max(0.0, kAutoAcceptAfter - o.waited)
            : 30.0;
        return accept + prepSecondsOf(r) + kDwellAtRestaurant + delivery;
      case OrderStatus.enPreparation:
        final prep = o.ready ? 0.0 : o.prepRemaining;
        return math.max(_secondsToRestaurant(o, c), prep) +
            kDwellAtRestaurant +
            delivery;
      case OrderStatus.enLivraison:
        if (c == null || c.phase != CourierPhase.versClient) {
          return kDwellAtClient;
        }
        return (1 - c.progress) * delivery + kDwellAtClient;
      case OrderStatus.livree:
        return 0;
    }
  }

  /// Minutes restantes affichées (temps accéléré converti en temps « réel »).
  int etaMinutes(Order o) => o.status == OrderStatus.livree
      ? 0
      : math.max(1, (secondsLeft(o) * kTimeScale / 60).ceil());

  /// Minutes avant l'arrivée du livreur au restaurant (0 : il est là).
  int courierArrivalMinutes(Order o) {
    final s = _secondsToRestaurant(o, courierOf(o));
    return s <= 0 ? 0 : math.max(1, (s * kTimeScale / 60).ceil());
  }

  /// Fourchette de livraison annoncée sur la fiche d'un restaurant.
  (int, int) deliveryWindow(Restaurant r, [int? area]) {
    final pts = _delivery(r.id, area ?? myArea);
    final ride =
        _length('${r.id}>${area ?? myArea}', pts) /
        Vehicle.scooter.simSpeed *
        kTimeScale /
        60;
    final base = r.prepMinutes + ride + 4;
    final lo = (base / 5).round() * 5;
    return (math.max(10, lo), math.max(10, lo) + 10);
  }

  /// Distance en kilomètres d'un restaurant au quartier du client.
  double distanceKm(Restaurant r, [int? area]) =>
      _length('${r.id}>${area ?? myArea}', _delivery(r.id, area ?? myArea)) /
      1000;

  // ---------------------------------------------------------------------------
  // Simulation
  // ---------------------------------------------------------------------------

  /// Avance la simulation de [d] (tests et préchauffage de la démo).
  void simulate(Duration d) {
    var left = d.inMilliseconds / 1000;
    while (left > 1e-9) {
      final dt = math.min(kTickSeconds, left);
      _step(dt);
      left -= dt;
    }
    _save();
    notifyListeners();
  }

  void _startTicker() {
    _ticker = Timer.periodic(
      Duration(milliseconds: (kTickSeconds * 1000).round()),
      (_) => _tick(),
    );
  }

  void _tick() {
    final events = _step(kTickSeconds);
    final moving = _couriers.any(
      (c) =>
          c.phase == CourierPhase.versRestaurant ||
          c.phase == CourierPhase.versClient,
    );
    final waiting = _orders.any((o) => o.isActive);
    _sinceSave += kTickSeconds;
    if (events || _sinceSave >= 5) {
      _save();
      _sinceSave = 0;
    }
    if (events || moving || waiting) notifyListeners();
  }

  bool _present(Courier c) => c.userId != null && _currentUser?.id == c.userId;

  /// Un pas de simulation ; vrai si un événement visible a eu lieu.
  bool _step(double dt) {
    var events = false;
    for (final o in [..._orders]) {
      if (!o.isActive) continue;
      final r = restaurantById(o.restaurantId);
      switch (o.status) {
        case OrderStatus.recue:
          o.waited += dt;
          if ((r?.autoPilot ?? true) && o.waited >= kAutoAcceptAfter) {
            _acceptQuietly(o);
            events = true;
          }
        case OrderStatus.enPreparation:
          if (!o.ready) {
            o.prepRemaining = math.max(0, o.prepRemaining - dt);
            if (o.prepRemaining == 0 && (r?.autoPilot ?? true)) {
              o.ready = true;
              o.readyAt = DateTime.now();
              events = true;
            }
          }
          if (o.courierId == null) events |= _dispatch(o, dt);
        case OrderStatus.enLivraison:
        case OrderStatus.livree:
          break;
      }
    }
    for (final c in _couriers) {
      events |= _move(c, dt);
    }
    if (traffic) events |= _trafficStep(dt);
    return events;
  }

  void _acceptQuietly(Order o) {
    o.status = OrderStatus.enPreparation;
    o.history[OrderStatus.enPreparation] = DateTime.now();
    o.prepRemaining = prepSecondsOf(restaurantById(o.restaurantId));
  }

  /// Trouve un livreur : d'abord le livreur de démo (s'il est en ligne et
  /// devant l'écran), sinon le livreur simulé libre le plus proche.
  bool _dispatch(Order o, double dt) {
    if (o.offeredTo != null) {
      final c = courierById(o.offeredTo);
      o.offerRemaining -= dt;
      final gone =
          c == null || !_present(c) || c.phase != CourierPhase.disponible;
      if (o.offerRemaining > 0 && !gone) return false;
      if (c != null && !gone) o.declinedBy.add(c.id); // laissée passer
      o.offeredTo = null;
      o.offerRemaining = 0;
      return true;
    }
    for (final c in _couriers) {
      if (c.isBot || !_present(c) || c.phase != CourierPhase.disponible) {
        continue;
      }
      if (o.declinedBy.contains(c.id) || offerFor(c) != null) continue;
      o.offeredTo = c.id;
      o.offerRemaining = kOfferWindow;
      return true;
    }
    final r = restaurantById(o.restaurantId);
    if (r == null) return false;
    Courier? best;
    var bestDistance = double.infinity;
    for (final c in _couriers) {
      if (!c.isBot || c.phase != CourierPhase.disponible) continue;
      final d = metresBetween(kAreas[c.area].position, r.position);
      if (d < bestDistance) {
        best = c;
        bestDistance = d;
      }
    }
    if (best == null) return false;
    _assign(o, best);
    return true;
  }

  void _assign(Order o, Courier c) {
    o.courierId = c.id;
    o.courierName = c.shortName;
    o.offeredTo = null;
    o.offerRemaining = 0;
    c.orderId = o.id;
    c.phase = CourierPhase.versRestaurant;
    c.progress = 0;
    c.dwell = 0;
  }

  bool _move(Courier c, double dt) {
    final o = jobOf(c);
    if (o == null) {
      if (c.phase.busy) {
        // Commande disparue (réinitialisation) : le livreur se libère.
        c.phase = CourierPhase.disponible;
        c.orderId = null;
        return true;
      }
      return false;
    }
    final autonomous = c.isBot || !_present(c);
    switch (c.phase) {
      case CourierPhase.versRestaurant:
      case CourierPhase.versClient:
        final toRestaurant = c.phase == CourierPhase.versRestaurant;
        final key = toRestaurant
            ? '${c.area}>${o.restaurantId}'
            : '${o.restaurantId}>${o.area}';
        final length = _length(key, legOf(c));
        c.progress = length <= 0
            ? 1
            : math.min(1, c.progress + c.vehicle.simSpeed * dt / length);
        if (c.progress >= 1) {
          c.phase = toRestaurant
              ? CourierPhase.auRestaurant
              : CourierPhase.chezClient;
          c.dwell = 0;
          return true;
        }
        return false;
      case CourierPhase.auRestaurant:
        if (!o.ready || !autonomous) return false;
        c.dwell += dt;
        if (c.dwell < kDwellAtRestaurant) return false;
        _pickup(o, c);
        return true;
      case CourierPhase.chezClient:
        if (!autonomous) return false;
        c.dwell += dt;
        if (c.dwell < kDwellAtClient) return false;
        _deliver(o, c);
        return true;
      case CourierPhase.horsLigne:
      case CourierPhase.disponible:
        return false;
    }
  }

  void _pickup(Order o, Courier c) {
    o.status = OrderStatus.enLivraison;
    o.history[OrderStatus.enLivraison] = DateTime.now();
    c.phase = CourierPhase.versClient;
    c.progress = 0;
    c.dwell = 0;
  }

  void _deliver(Order o, Courier c) {
    o.status = OrderStatus.livree;
    o.history[OrderStatus.livree] = DateTime.now();
    c.area = o.area;
    c.orderId = null;
    c.phase = CourierPhase.disponible;
    c.progress = 0;
    c.dwell = 0;
    c.deliveries++;
    c.earningsCents += payoutFor(o);
    _pruneBackground();
  }

  List<Restaurant> _trafficRestaurants() => _restaurants
      .where(
        (r) =>
            r.autoPilot &&
            r.open &&
            _dishes.any((d) => d.restaurantId == r.id && d.available),
      )
      .toList();

  bool _trafficStep(double dt) {
    _trafficCountdown -= dt;
    if (_trafficCountdown > 0) return false;
    _trafficCountdown = 8 + _rng.nextDouble() * 8;
    // Le livreur de démo attend une course : on autorise un peu plus de trafic.
    final demoWaiting = _couriers.any(
      (c) =>
          _present(c) &&
          c.phase == CourierPhase.disponible &&
          offerFor(c) == null,
    );
    final cap = kMaxBackgroundActive + (demoWaiting ? 2 : 0);
    final active = _orders.where((o) => o.background && o.isActive).length;
    if (active >= cap) return false;
    return _spawnBackground() != null;
  }

  /// Une commande d'un autre client (simulée), dans un restaurant automatique.
  Order? _spawnBackground({Restaurant? at}) {
    final candidates = at == null ? _trafficRestaurants() : [at];
    if (candidates.isEmpty) return null;
    final r = candidates[_rng.nextInt(candidates.length)];
    final menu =
        _dishes.where((d) => d.restaurantId == r.id && d.available).toList()
          ..shuffle(_rng);
    if (menu.isEmpty) return null;
    final picked = menu.take(1 + _rng.nextInt(math.min(3, menu.length)));
    final items = [
      for (final d in picked)
        OrderItem(
          dishId: d.id,
          name: d.name,
          unitPriceCents: d.priceCents,
          quantity: _rng.nextInt(4) == 0 ? 2 : 1,
        ),
    ];
    final area = _rng.nextInt(kAreas.length);
    final addresses = kAreaAddresses[area];
    final card = _rng.nextBool();
    final id = _nextOrderId++;
    final order = Order(
      id: id,
      userId: 'bg-$id',
      customerName:
          kBackgroundCustomers[_rng.nextInt(kBackgroundCustomers.length)],
      restaurantId: r.id,
      restaurantName: r.name,
      items: items,
      subtotalCents: items.fold(0, (s, i) => s + i.totalCents),
      deliveryFeeCents: r.deliveryFeeCents,
      discountCents: 0,
      address: addresses[_rng.nextInt(addresses.length)],
      area: area,
      payment: card ? PaymentMethod.carteTest : PaymentMethod.especes,
      cardLast4: card ? '4242' : null,
      createdAt: DateTime.now(),
      background: true,
    );
    _orders.add(order);
    return order;
  }

  /// On garde les 25 dernières commandes simulées livrées.
  void _pruneBackground() {
    final done = _orders.where((o) => o.background && !o.isActive).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final extra = done.length - 25;
    if (extra > 0) {
      final drop = done.take(extra).toSet();
      _orders.removeWhere(drop.contains);
    }
  }

  // ---------------------------------------------------------------------------
  // Persistance
  // ---------------------------------------------------------------------------

  void _seed() {
    _users = seedUsers();
    _restaurants = seedRestaurants();
    _dishes = seedDishes();
    _reviews = seedReviews();
    _orders = seedOrders();
    _promos = seedPromos();
    _couriers = seedCouriers();
    _nextOrderId = 1042;
    _trafficCountdown = 3;
    // La ville vit déjà à l'ouverture : quelques commandes d'autres clients,
    // et une vingtaine de secondes d'avance pour que des livreurs roulent.
    if (traffic) {
      for (var i = 0; i < 3; i++) {
        _spawnBackground();
      }
    }
    for (var t = 0.0; t < 20; t += kTickSeconds) {
      _step(kTickSeconds);
    }
  }

  void _restore() {
    final raw = _prefs.getString(_storageKey);
    if (raw == null) {
      _seed();
      return;
    }
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      _users = (j['users'] as List).map((e) => AppUser.fromJson(e)).toList();
      _restaurants = (j['restaurants'] as List)
          .map((e) => Restaurant.fromJson(e))
          .toList();
      _dishes = (j['dishes'] as List).map((e) => Dish.fromJson(e)).toList();
      _reviews = (j['reviews'] as List).map((e) => Review.fromJson(e)).toList();
      _orders = (j['orders'] as List).map((e) => Order.fromJson(e)).toList();
      _promos = (j['promos'] as List)
          .map((e) => PromoCode.fromJson(e))
          .toList();
      _couriers = (j['couriers'] as List)
          .map((e) => Courier.fromJson(e))
          .toList();
      _nextOrderId = j['nextOrderId'] ?? 1042;
      final uid = j['currentUserId'];
      _currentUser = uid == null
          ? null
          : _users.where((u) => u.id == uid).firstOrNull;
      _repair();
    } catch (_) {
      // Données corrompues ou ancien format : on repart de la démo.
      _seed();
    }
  }

  /// Remet d'aplomb les liens livreur ↔ commande après un rechargement.
  void _repair() {
    for (final c in _couriers) {
      final o = jobOf(c);
      if (c.phase.busy && (o == null || !o.isActive || o.courierId != c.id)) {
        c.phase = CourierPhase.disponible;
        c.orderId = null;
        c.progress = 0;
      }
    }
    for (final o in _orders) {
      if (!o.isActive || o.courierId == null) continue;
      final c = courierOf(o);
      if (c == null || c.orderId != o.id) {
        o.courierId = null;
        o.courierName = null;
        if (o.status == OrderStatus.enLivraison) {
          o.status = OrderStatus.livree;
          o.history[OrderStatus.livree] = DateTime.now();
        }
      }
    }
  }

  void _save() {
    if (connectedMode) return;
    final data = {
      'users': _users.map((e) => e.toJson()).toList(),
      'restaurants': _restaurants.map((e) => e.toJson()).toList(),
      'dishes': _dishes.map((e) => e.toJson()).toList(),
      'reviews': _reviews.map((e) => e.toJson()).toList(),
      'orders': _orders.map((e) => e.toJson()).toList(),
      'promos': _promos.map((e) => e.toJson()).toList(),
      'couriers': _couriers.map((e) => e.toJson()).toList(),
      'nextOrderId': _nextOrderId,
      'currentUserId': _currentUser?.id,
    };
    _prefs.setString(_storageKey, jsonEncode(data));
  }

  @override
  void dispose() {
    _remote?.disconnect();
    _ticker?.cancel();
    super.dispose();
  }
}
