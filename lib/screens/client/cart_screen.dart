import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/cart.dart';
import '../../theme/brand.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/live_map.dart';
import '../../widgets/zellige.dart';
import 'checkout_screen.dart';
import 'restaurant_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key, required this.onBrowse});
  final VoidCallback onBrowse;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _promo = TextEditingController();
  String? _promoError;

  @override
  void dispose() {
    _promo.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final cart = context.read<Cart>();
    final found = context.read<AppState>().findPromo(_promo.text);
    setState(() => _promoError = cart.applyPromo(found, _promo.text));
    if (_promoError == null) {
      FocusScope.of(context).unfocus();
      showSnack(context, 'Code ${found!.code} appliqué : ${found.description}');
    }
  }

  void _remove(CartLine line) {
    final cart = context.read<Cart>();
    final index = cart.remove(line.dish);
    showSnack(
      context,
      '${line.dish.name} retiré',
      actionLabel: 'Annuler',
      onAction: () => cart.restore(line, index),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<Cart>();
    final brand = context.brand;

    return Scaffold(
      appBar: DzAppBar(title: const Text('Panier')),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Votre panier est vide',
              message: 'Choisissez un restaurant et ajoutez vos plats : un tajine, des mezze, une moussaka…',
              action: FilledButton(
                onPressed: widget.onBrowse,
                child: const Text('Voir les restaurants'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                if (cart.restaurant case final r?) _CartRestaurant(r),
                for (final line in cart.lines)
                  Dismissible(
                    key: ValueKey(line.dish.id),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => _remove(line),
                    background: Container(
                      color: context.colors.errorContainer,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 24),
                      child: Icon(
                        Icons.delete_outline,
                        color: context.colors.onErrorContainer,
                      ),
                    ),
                    child: _CartLineTile(
                      line: line,
                      onRemove: () => _remove(line),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: cart.promo == null
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _promo,
                                textCapitalization:
                                    TextCapitalization.characters,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _applyPromo(),
                                decoration: InputDecoration(
                                  labelText: 'Code promo',
                                  hintText: 'ex. BIENVENUE10',
                                  errorText: _promoError,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 52,
                              child: OutlinedButton(
                                onPressed: _applyPromo,
                                child: const Text('Appliquer'),
                              ),
                            ),
                          ],
                        )
                      : Container(
                          padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
                          decoration: BoxDecoration(
                            color: context.colors.tertiaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.local_offer_outlined,
                                color: context.colors.onTertiaryContainer,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${cart.promo!.code} · ${cart.promo!.description}',
                                  style: context.text.bodyMedium!.copyWith(
                                    color: context.colors.onTertiaryContainer,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Retirer le code promo',
                                onPressed: () {
                                  cart.clearPromo();
                                  _promo.clear();
                                },
                                icon: Icon(
                                  Icons.close,
                                  color: context.colors.onTertiaryContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: Column(
                    children: [
                      AmountRow(label: 'Sous-total', cents: cart.subtotalCents),
                      AmountRow(
                        label: 'Livraison',
                        cents: cart.deliveryFeeCents,
                      ),
                      if (cart.discountCents > 0)
                        AmountRow(
                          label: 'Remise ${cart.promo!.code}',
                          cents: cart.discountCents,
                          negative: true,
                        ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(),
                      ),
                      AmountRow(
                        label: 'Total',
                        cents: cart.totalCents,
                        strong: true,
                      ),
                    ],
                  ),
                ),
                if (cart.missingForMinimumCents > 0)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: context.colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Encore ${dirhams(cart.missingForMinimumCents)} pour atteindre le minimum de commande de ${cart.restaurant!.name} (${dirhams(cart.restaurant!.minOrderCents)}).',
                        style: context.text.bodyMedium!.copyWith(
                          color: context.colors.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : Container(
              decoration: BoxDecoration(
                color: brand.card,
                border: Border(top: BorderSide(color: brand.hairline)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: FilledButton(
                    onPressed:
                        cart.missingForMinimumCents > 0 ||
                            !(cart.restaurant?.open ?? false)
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CheckoutScreen(),
                            ),
                          ),
                    child: Text(
                      cart.restaurant?.open ?? false
                          ? 'Valider la commande · ${dirhams(cart.totalCents)}'
                          : 'Restaurant fermé pour le moment',
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({required this.line, required this.onRemove});
  final CartLine line;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.brand.card,
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
      child: Row(
        children: [
          DishImage(
            image: line.dish.image,
            label: line.dish.name,
            width: 64,
            height: 64,
            radius: 32,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.dish.name,
                  style: context.text.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  dirhams(line.totalCents),
                  style: context.text.bodyMedium!.copyWith(
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          QuantityStepper(
            value: line.quantity,
            itemName: line.dish.name,
            onChanged: (q) => q == 0
                ? onRemove()
                : context.read<Cart>().setQuantity(line.dish, q),
          ),
        ],
      ),
    );
  }
}

/// Le restaurant du panier, avec un retour vers sa carte.
class _CartRestaurant extends StatelessWidget {
  const _CartRestaurant(this.restaurant);
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
      child: Row(
        children: [
          RestaurantPin(restaurant: restaurant, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Votre commande chez',
                  style: context.text.labelMedium!.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                Text(restaurant.name, style: context.text.titleMedium),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => RestaurantScreen(restaurantId: restaurant.id),
              ),
            ),
            child: const Text('Ajouter des plats'),
          ),
        ],
      ),
    );
  }
}
