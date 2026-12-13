import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../state/cart.dart';

/// Ajoute un plat au panier. Un panier ne contient qu'un restaurant : si le
/// plat vient d'ailleurs, on demande avant de vider le panier.
/// Retourne `true` si le plat a été ajouté.
Future<bool> addDishToCart(
  BuildContext context,
  Dish dish, {
  int quantity = 1,
}) async {
  final cart = context.read<Cart>();
  final restaurant = context.read<AppState>().restaurantById(dish.restaurantId);
  if (restaurant == null || !restaurant.open) return false;
  if (cart.conflictsWith(dish)) {
    final ok = await confirmNewCart(context, cart.restaurant!, restaurant);
    if (!ok) return false;
  }
  cart.add(dish, restaurant, quantity);
  return true;
}

/// « Commencer un nouveau panier ? » quand on change de restaurant.
Future<bool> confirmNewCart(
  BuildContext context,
  Restaurant current,
  Restaurant next,
) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Commencer un nouveau panier ?'),
      content: Text(
        'Votre panier contient des plats de ${current.name}. '
        'Une commande vient d’un seul restaurant : on le vide pour ajouter '
        'ce plat de ${next.name}.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Garder mon panier'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Nouveau panier'),
        ),
      ],
    ),
  );
  return ok ?? false;
}
