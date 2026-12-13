import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../utils/format.dart';

/// Panier du client : un seul restaurant à la fois, lignes, quantités et
/// code promo appliqué.
class Cart extends ChangeNotifier {
  final List<CartLine> _lines = [];
  Restaurant? _restaurant;
  PromoCode? _promo;

  List<CartLine> get lines => List.unmodifiable(_lines);
  bool get isEmpty => _lines.isEmpty;
  int get count => _lines.fold(0, (s, l) => s + l.quantity);
  int get subtotalCents => _lines.fold(0, (s, l) => s + l.totalCents);

  /// Le restaurant dont viennent les plats du panier.
  Restaurant? get restaurant => isEmpty ? null : _restaurant;
  PromoCode? get promo => _promo;
  int get discountCents => _promo?.discountFor(subtotalCents) ?? 0;
  int get deliveryFeeCents =>
      isEmpty ? 0 : (_restaurant?.deliveryFeeCents ?? 0);
  int get totalCents => subtotalCents + deliveryFeeCents - discountCents;

  /// Montant manquant pour atteindre le minimum de commande du restaurant.
  int get missingForMinimumCents {
    final min = restaurant?.minOrderCents ?? 0;
    return subtotalCents >= min ? 0 : min - subtotalCents;
  }

  /// Le panier contient-il les plats d'un autre restaurant ?
  bool conflictsWith(Dish dish) =>
      !isEmpty && _restaurant != null && _restaurant!.id != dish.restaurantId;

  int quantityOf(String dishId) {
    for (final l in _lines) {
      if (l.dish.id == dishId) return l.quantity;
    }
    return 0;
  }

  /// Ajoute un plat. Un panier d'un autre restaurant est d'abord vidé
  /// (l'interface demande confirmation avant).
  void add(Dish dish, Restaurant restaurant, [int quantity = 1]) {
    if (conflictsWith(dish)) {
      _lines.clear();
      _promo = null;
    }
    _restaurant = restaurant;
    for (final l in _lines) {
      if (l.dish.id == dish.id) {
        l.quantity = (l.quantity + quantity).clamp(1, 20);
        notifyListeners();
        return;
      }
    }
    _lines.add(CartLine(dish, quantity.clamp(1, 20)));
    notifyListeners();
  }

  void setQuantity(Dish dish, int quantity) {
    if (quantity <= 0) {
      remove(dish);
      return;
    }
    for (final l in _lines) {
      if (l.dish.id == dish.id) l.quantity = quantity.clamp(1, 20);
    }
    notifyListeners();
  }

  /// Retourne l'index retiré (pour pouvoir annuler).
  int remove(Dish dish) {
    final i = _lines.indexWhere((l) => l.dish.id == dish.id);
    if (i != -1) _lines.removeAt(i);
    if (_lines.isEmpty) _promo = null;
    notifyListeners();
    return i;
  }

  void restore(CartLine line, int index) {
    _lines.insert(index.clamp(0, _lines.length), line);
    notifyListeners();
  }

  /// Message d'erreur, ou `null` si le code est appliqué.
  String? applyPromo(PromoCode? promo, String typed) {
    if (typed.trim().isEmpty) return 'Saisissez un code.';
    if (promo == null) return 'Ce code n’existe pas.';
    if (!promo.active) return 'Ce code a expiré.';
    if (promo.restaurantId != null && promo.restaurantId != restaurant?.id) {
      return 'Ce code n’est pas valable dans ce restaurant.';
    }
    if (subtotalCents < promo.minSubtotalCents) {
      return 'Ce code s’applique dès ${dirhams(promo.minSubtotalCents)} d’achat.';
    }
    _promo = promo;
    notifyListeners();
    return null;
  }

  void clearPromo() {
    _promo = null;
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    _promo = null;
    _restaurant = null;
    notifyListeners();
  }
}
