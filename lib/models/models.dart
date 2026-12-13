// Modèles de données de la plateforme Dar Zaafrane (plusieurs restaurants,
// une flotte de livreurs). Tous les montants sont stockés en centimes (int)
// pour éviter les erreurs d'arrondi.

import 'package:latlong2/latlong.dart';

import '../data/routes.dart';

enum UserRole { client, restaurateur, livreur, operations }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
    UserRole.client => 'Client',
    UserRole.restaurateur => 'Restaurateur',
    UserRole.livreur => 'Livreur',
    UserRole.operations => 'Opérations',
  };
}

class AppUser {
  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    this.role = UserRole.client,
    this.phone = '',
    this.address = '',
    this.restaurantId,
  });

  final String id;
  String name;
  String email;
  String passwordHash;
  final UserRole role;
  String phone;
  String address;

  /// Restaurant géré (rôle restaurateur uniquement).
  final String? restaurantId;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'passwordHash': passwordHash,
    'role': role.name,
    'phone': phone,
    'address': address,
    'restaurantId': restaurantId,
  };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    id: j['id'],
    name: j['name'],
    email: j['email'],
    passwordHash: j['passwordHash'],
    role: UserRole.values.byName(j['role']),
    phone: j['phone'] ?? '',
    address: j['address'] ?? '',
    restaurantId: j['restaurantId'],
  );
}

/// Cuisines proposées sur la plateforme (filtre de l'accueil).
enum Cuisine { marocain, libanais, turc, tunisien, grec, vegetarien, douceurs }

extension CuisineLabel on Cuisine {
  String get label => switch (this) {
    Cuisine.marocain => 'Marocain',
    Cuisine.libanais => 'Libanais',
    Cuisine.turc => 'Turc',
    Cuisine.tunisien => 'Tunisien',
    Cuisine.grec => 'Grec',
    Cuisine.vegetarien => 'Végétarien',
    Cuisine.douceurs => 'Douceurs',
  };
}

/// Un restaurant partenaire de la plateforme.
class Restaurant {
  Restaurant({
    required this.id,
    required this.name,
    required this.monogram,
    required this.cuisine,
    required this.tagline,
    required this.cover,
    required this.address,
    required this.prepMinutes,
    required this.deliveryFeeCents,
    required this.minOrderCents,
    required this.priceLevel,
    this.autoPilot = true,
    this.open = true,
  });

  final String id;
  final String name;

  /// Initiales affichées dans le médaillon étoilé (ex. « RZ »).
  final String monogram;
  final Cuisine cuisine;
  final String tagline;

  /// Photo de couverture (asset).
  final String cover;
  final String address;

  /// Temps de préparation moyen annoncé, en minutes.
  int prepMinutes;
  int deliveryFeeCents;
  int minOrderCents;

  /// 1 à 3 : petits prix, prix moyens, haut de gamme.
  final int priceLevel;

  /// Démo : le restaurant accepte et prépare seul les commandes.
  bool autoPilot;

  /// Fermé : la carte reste consultable, on ne peut pas commander.
  bool open;

  LatLng get position =>
      kRestaurantPositions[id] ?? const LatLng(31.63045, -7.99344);
  String get priceText => switch (priceLevel) {
    1 => 'Petits prix',
    2 => 'Prix moyens',
    _ => 'Haut de gamme',
  };
  bool get freeDelivery => deliveryFeeCents == 0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'monogram': monogram,
    'cuisine': cuisine.name,
    'tagline': tagline,
    'cover': cover,
    'address': address,
    'prepMinutes': prepMinutes,
    'deliveryFeeCents': deliveryFeeCents,
    'minOrderCents': minOrderCents,
    'priceLevel': priceLevel,
    'autoPilot': autoPilot,
    'open': open,
  };

  factory Restaurant.fromJson(Map<String, dynamic> j) => Restaurant(
    id: j['id'],
    name: j['name'],
    monogram: j['monogram'],
    cuisine: Cuisine.values.byName(j['cuisine']),
    tagline: j['tagline'],
    cover: j['cover'],
    address: j['address'],
    prepMinutes: j['prepMinutes'],
    deliveryFeeCents: j['deliveryFeeCents'],
    minOrderCents: j['minOrderCents'],
    priceLevel: j['priceLevel'],
    autoPilot: j['autoPilot'] ?? true,
    open: j['open'] ?? true,
  );
}

enum DishCategory { entree, plat, dessert, boisson }

extension DishCategoryLabel on DishCategory {
  String get label => switch (this) {
    DishCategory.entree => 'Entrées',
    DishCategory.plat => 'Plats',
    DishCategory.dessert => 'Desserts',
    DishCategory.boisson => 'Boissons',
  };
  String get singular => switch (this) {
    DishCategory.entree => 'Entrée',
    DishCategory.plat => 'Plat',
    DishCategory.dessert => 'Dessert',
    DishCategory.boisson => 'Boisson',
  };
}

class Dish {
  Dish({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.category,
    required this.description,
    required this.ingredients,
    required this.priceCents,
    required this.image,
    this.available = true,
    this.vegetarian = false,
    this.spicy = false,
  });

  final String id;
  final String restaurantId;
  String name;
  DishCategory category;
  String description;
  List<String> ingredients;
  int priceCents;

  /// Chemin d'asset (`assets/...`) ou URL `http(s)://`.
  String image;
  bool available;
  bool vegetarian;
  bool spicy;

  Map<String, dynamic> toJson() => {
    'id': id,
    'restaurantId': restaurantId,
    'name': name,
    'category': category.name,
    'description': description,
    'ingredients': ingredients,
    'priceCents': priceCents,
    'image': image,
    'available': available,
    'vegetarian': vegetarian,
    'spicy': spicy,
  };

  factory Dish.fromJson(Map<String, dynamic> j) => Dish(
    id: j['id'],
    restaurantId: j['restaurantId'],
    name: j['name'],
    category: DishCategory.values.byName(j['category']),
    description: j['description'],
    ingredients: List<String>.from(j['ingredients']),
    priceCents: j['priceCents'],
    image: j['image'],
    available: j['available'] ?? true,
    vegetarian: j['vegetarian'] ?? false,
    spicy: j['spicy'] ?? false,
  );
}

class Review {
  Review({
    required this.id,
    required this.dishId,
    required this.userId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.date,
    this.orderId,
  });

  final String id;
  final String dishId;
  final String userId;
  final String userName;
  final int rating; // 1 à 5
  final String comment;
  final DateTime date;
  final int? orderId;

  Map<String, dynamic> toJson() => {
    'id': id,
    'dishId': dishId,
    'userId': userId,
    'userName': userName,
    'rating': rating,
    'comment': comment,
    'date': date.toIso8601String(),
    'orderId': orderId,
  };

  factory Review.fromJson(Map<String, dynamic> j) => Review(
    id: j['id'],
    dishId: j['dishId'],
    userId: j['userId'],
    userName: j['userName'],
    rating: j['rating'],
    comment: j['comment'],
    date: DateTime.parse(j['date']),
    orderId: j['orderId'],
  );
}

/// Les quatre statuts imposés par le cahier des charges.
enum OrderStatus { recue, enPreparation, enLivraison, livree }

extension OrderStatusLabel on OrderStatus {
  String get label => switch (this) {
    OrderStatus.recue => 'Reçue',
    OrderStatus.enPreparation => 'En préparation',
    OrderStatus.enLivraison => 'En livraison',
    OrderStatus.livree => 'Livrée',
  };

  /// Libellé court pour les pastilles d'étapes.
  String get shortLabel => switch (this) {
    OrderStatus.recue => 'Reçue',
    OrderStatus.enPreparation => 'Préparation',
    OrderStatus.enLivraison => 'Livraison',
    OrderStatus.livree => 'Livrée',
  };

  /// Phrase affichée au client.
  String get clientMessage => switch (this) {
    OrderStatus.recue => 'Le restaurant doit confirmer votre commande.',
    OrderStatus.enPreparation => 'La cuisine prépare vos plats.',
    OrderStatus.enLivraison => 'Votre livreur est en route.',
    OrderStatus.livree => 'Commande livrée. Bon appétit !',
  };

  OrderStatus? get next => index + 1 < OrderStatus.values.length
      ? OrderStatus.values[index + 1]
      : null;
}

class OrderItem {
  OrderItem({
    required this.dishId,
    required this.name,
    required this.unitPriceCents,
    required this.quantity,
  });

  final String dishId;
  final String name;
  final int unitPriceCents;
  final int quantity;

  int get totalCents => unitPriceCents * quantity;

  Map<String, dynamic> toJson() => {
    'dishId': dishId,
    'name': name,
    'unitPriceCents': unitPriceCents,
    'quantity': quantity,
  };

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
    dishId: j['dishId'],
    name: j['name'],
    unitPriceCents: j['unitPriceCents'],
    quantity: j['quantity'],
  );
}

enum PaymentMethod { carteTest, especes }

extension PaymentMethodLabel on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.carteTest => 'Carte bancaire (mode test)',
    PaymentMethod.especes => 'Espèces à la livraison',
  };
}

class Order {
  Order({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.restaurantId,
    required this.restaurantName,
    required this.items,
    required this.subtotalCents,
    required this.deliveryFeeCents,
    required this.discountCents,
    required this.address,
    required this.area,
    required this.payment,
    required this.createdAt,
    this.promoCode,
    this.cardLast4,
    this.note = '',
    this.status = OrderStatus.recue,
    Map<OrderStatus, DateTime>? history,
    this.courierId,
    this.courierName,
    this.ready = false,
    this.readyAt,
    this.prepRemaining = 0,
    this.waited = 0,
    this.offeredTo,
    this.offerRemaining = 0,
    Set<String>? declinedBy,
    this.background = false,
  }) : history = history ?? {OrderStatus.recue: createdAt},
       declinedBy = declinedBy ?? {};

  final int id;
  final String userId;
  final String customerName;
  final String restaurantId;
  final String restaurantName;
  final List<OrderItem> items;
  final int subtotalCents;
  final int deliveryFeeCents;
  final int discountCents;
  final String? promoCode;
  final String address;

  /// Index dans `kAreas` : le quartier livré, position de l'adresse sur la carte.
  final int area;
  final PaymentMethod payment;
  final String? cardLast4;
  final String note;
  final DateTime createdAt;
  OrderStatus status;
  final Map<OrderStatus, DateTime> history;
  String? courierId;
  String? courierName;

  /// La cuisine a terminé : le livreur peut récupérer la commande.
  bool ready;
  DateTime? readyAt;

  // --- Simulation (secondes réelles) ---------------------------------------

  /// Préparation restante avant que la commande soit prête.
  double prepRemaining;

  /// Temps passé au statut « reçue ».
  double waited;

  /// Livreur à qui la course est proposée, et temps restant pour accepter.
  String? offeredTo;
  double offerRemaining;

  /// Livreurs ayant refusé (ou laissé passer) la course.
  final Set<String> declinedBy;

  /// Commande d'un autre client, générée par la simulation de trafic.
  final bool background;

  int get totalCents => subtotalCents + deliveryFeeCents - discountCents;
  int get itemCount => items.fold(0, (s, i) => s + i.quantity);
  bool get isActive => status != OrderStatus.livree;
  DeliveryArea get destination => kAreas[area];

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'customerName': customerName,
    'restaurantId': restaurantId,
    'restaurantName': restaurantName,
    'items': items.map((e) => e.toJson()).toList(),
    'subtotalCents': subtotalCents,
    'deliveryFeeCents': deliveryFeeCents,
    'discountCents': discountCents,
    'promoCode': promoCode,
    'address': address,
    'area': area,
    'payment': payment.name,
    'cardLast4': cardLast4,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
    'history': history.map((k, v) => MapEntry(k.name, v.toIso8601String())),
    'courierId': courierId,
    'courierName': courierName,
    'ready': ready,
    'readyAt': readyAt?.toIso8601String(),
    'prepRemaining': prepRemaining,
    'waited': waited,
    'offeredTo': offeredTo,
    'offerRemaining': offerRemaining,
    'declinedBy': declinedBy.toList(),
    'background': background,
  };

  factory Order.fromJson(Map<String, dynamic> j) => Order(
    id: j['id'],
    userId: j['userId'],
    customerName: j['customerName'],
    restaurantId: j['restaurantId'],
    restaurantName: j['restaurantName'],
    items: (j['items'] as List).map((e) => OrderItem.fromJson(e)).toList(),
    subtotalCents: j['subtotalCents'],
    deliveryFeeCents: j['deliveryFeeCents'],
    discountCents: j['discountCents'],
    promoCode: j['promoCode'],
    address: j['address'],
    area: j['area'],
    payment: PaymentMethod.values.byName(j['payment']),
    cardLast4: j['cardLast4'],
    note: j['note'] ?? '',
    createdAt: DateTime.parse(j['createdAt']),
    status: OrderStatus.values.byName(j['status']),
    history: (j['history'] as Map<String, dynamic>).map(
      (k, v) => MapEntry(OrderStatus.values.byName(k), DateTime.parse(v)),
    ),
    courierId: j['courierId'],
    courierName: j['courierName'],
    ready: j['ready'] ?? false,
    readyAt: j['readyAt'] == null ? null : DateTime.parse(j['readyAt']),
    prepRemaining: (j['prepRemaining'] as num? ?? 0).toDouble(),
    waited: (j['waited'] as num? ?? 0).toDouble(),
    offeredTo: j['offeredTo'],
    offerRemaining: (j['offerRemaining'] as num? ?? 0).toDouble(),
    declinedBy: {...List<String>.from(j['declinedBy'] ?? const [])},
    background: j['background'] ?? false,
  );
}

enum Vehicle { velo, scooter, moto }

extension VehicleInfo on Vehicle {
  String get label => switch (this) {
    Vehicle.velo => 'Vélo',
    Vehicle.scooter => 'Scooter',
    Vehicle.moto => 'Moto',
  };

  /// Vitesse simulée, en mètres par seconde réelle (temps accéléré).
  double get simSpeed => switch (this) {
    Vehicle.velo => 48,
    Vehicle.scooter => 72,
    Vehicle.moto => 84,
  };
}

/// Où en est un livreur.
enum CourierPhase {
  horsLigne,
  disponible,
  versRestaurant,
  auRestaurant,
  versClient,
  chezClient,
}

extension CourierPhaseLabel on CourierPhase {
  String get label => switch (this) {
    CourierPhase.horsLigne => 'Hors ligne',
    CourierPhase.disponible => 'Disponible',
    CourierPhase.versRestaurant => 'Vers le restaurant',
    CourierPhase.auRestaurant => 'Au restaurant',
    CourierPhase.versClient => 'En livraison',
    CourierPhase.chezClient => 'Chez le client',
  };

  bool get busy =>
      this != CourierPhase.horsLigne && this != CourierPhase.disponible;
}

/// Un livreur de la flotte. Les livreurs « simulés » (sans compte) roulent
/// seuls ; le livreur de démo est piloté depuis l'espace livreur.
class Courier {
  Courier({
    required this.id,
    required this.name,
    required this.vehicle,
    required this.rating,
    this.userId,
    this.area = 0,
    this.phase = CourierPhase.disponible,
    this.orderId,
    this.progress = 0,
    this.dwell = 0,
    this.deliveries = 0,
    this.earningsCents = 0,
  });

  final String id;
  final String name;
  final Vehicle vehicle;
  final double rating;

  /// Compte associé (livreur de démo) ; `null` pour un livreur simulé.
  final String? userId;

  /// Quartier où il se trouve quand il attend une course.
  int area;
  CourierPhase phase;
  int? orderId;

  /// Avancement sur le trajet en cours, de 0 à 1.
  double progress;

  /// Temps passé sur place (restaurant ou client), en secondes réelles.
  double dwell;
  int deliveries;
  int earningsCents;

  bool get isBot => userId == null;
  String get firstName => name.split(' ').first;

  /// « Nadia K. » : ce que voient les clients et les restaurants.
  String get shortName {
    final parts = name.split(' ');
    return parts.length < 2 ? name : '${parts.first} ${parts.last[0]}.';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'vehicle': vehicle.name,
    'rating': rating,
    'userId': userId,
    'area': area,
    'phase': phase.name,
    'orderId': orderId,
    'progress': progress,
    'dwell': dwell,
    'deliveries': deliveries,
    'earningsCents': earningsCents,
  };

  factory Courier.fromJson(Map<String, dynamic> j) => Courier(
    id: j['id'],
    name: j['name'],
    vehicle: Vehicle.values.byName(j['vehicle']),
    rating: (j['rating'] as num).toDouble(),
    userId: j['userId'],
    area: j['area'] ?? 0,
    phase: CourierPhase.values.byName(j['phase']),
    orderId: j['orderId'],
    progress: (j['progress'] as num? ?? 0).toDouble(),
    dwell: (j['dwell'] as num? ?? 0).toDouble(),
    deliveries: j['deliveries'] ?? 0,
    earningsCents: j['earningsCents'] ?? 0,
  );
}

class PromoCode {
  PromoCode({
    required this.code,
    required this.description,
    this.percent = 0,
    this.amountCents = 0,
    this.minSubtotalCents = 0,
    this.active = true,
    this.restaurantId,
  });

  final String code;

  /// Restaurant qui offre le code ; `null` : valable partout.
  final String? restaurantId;
  String description;
  int percent;
  int amountCents;
  int minSubtotalCents;
  bool active;

  int discountFor(int subtotalCents) {
    if (!active || subtotalCents < minSubtotalCents) return 0;
    final d = percent > 0
        ? (subtotalCents * percent / 100).round()
        : amountCents;
    return d.clamp(0, subtotalCents);
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    'description': description,
    'percent': percent,
    'amountCents': amountCents,
    'minSubtotalCents': minSubtotalCents,
    'active': active,
    'restaurantId': restaurantId,
  };

  factory PromoCode.fromJson(Map<String, dynamic> j) => PromoCode(
    code: j['code'],
    description: j['description'],
    percent: j['percent'] ?? 0,
    amountCents: j['amountCents'] ?? 0,
    minSubtotalCents: j['minSubtotalCents'] ?? 0,
    active: j['active'] ?? true,
    restaurantId: j['restaurantId'],
  );
}

class CartLine {
  CartLine(this.dish, this.quantity);
  final Dish dish;
  int quantity;
  int get totalCents => dish.priceCents * quantity;
}
