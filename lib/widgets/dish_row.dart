import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../screens/client/dish_detail_screen.dart';
import '../state/app_state.dart';
import '../state/cart.dart';
import '../theme/brand.dart';
import '../utils/format.dart';
import 'cart_actions.dart';
import 'common.dart';

/// Ligne de carte : photo ronde, nom, ingrédients, prix, note et ajout rapide.
/// Un plat épuisé reste visible, barré et grisé, au lieu de disparaître.
class DishRow extends StatelessWidget {
  const DishRow({super.key, required this.dish, this.showRestaurant = false});
  final Dish dish;

  /// Dans la recherche globale : « chez Beyrouth Mezze » sous le nom.
  final bool showRestaurant;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final inCart = context.select<Cart, int>((c) => c.quantityOf(dish.id));
    final restaurant = state.restaurantById(dish.restaurantId);
    final soldOut = !dish.available;
    final orderable = !soldOut && (restaurant?.open ?? false);
    final muted = context.colors.onSurfaceVariant;

    return Material(
      color: context.brand.card,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DishDetailScreen(dishId: dish.id)),
        ),
        child: Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: context.brand.hairline)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 12, 12),
          child: Row(
            children: [
              Opacity(
                opacity: soldOut ? .45 : 1,
                child: Hero(
                  tag: 'dish-${dish.id}',
                  child: DishImage(
                    image: dish.image,
                    label: dish.name,
                    width: 84,
                    height: 84,
                    radius: 42,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dish.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium!.copyWith(
                        color: soldOut ? muted : null,
                        decoration: soldOut ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (showRestaurant && restaurant != null)
                      Text(
                        'chez ${restaurant.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelMedium!.copyWith(
                          color: context.colors.primary,
                        ),
                      )
                    else
                      Text(
                        dish.ingredients.join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall!.copyWith(color: muted),
                      ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          dirhams(dish.priceCents),
                          style: context.text.titleMedium!.copyWith(
                            fontWeight: FontWeight.w700,
                            color: soldOut ? muted : null,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: soldOut
                              ? Text(
                                  'Épuisé ce soir',
                                  style: context.text.labelMedium!.copyWith(
                                    color: context.colors.error,
                                  ),
                                )
                              : RatingLabel(
                                  rating: state.ratingOf(dish.id),
                                  count: state.ratingCountOf(dish.id),
                                  compact: true,
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              if (orderable)
                _AddButton(dish: dish, inCart: inCart)
              else
                const SizedBox(width: 48),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.dish, required this.inCart});
  final Dish dish;
  final int inCart;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return IconButton.filled(
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
      tooltip: inCart > 0
          ? 'Ajouter encore ${dish.name} (déjà $inCart)'
          : 'Ajouter ${dish.name} au panier',
      style: IconButton.styleFrom(
        backgroundColor: brand.accent,
        foregroundColor: brand.onAccent,
        fixedSize: const Size(40, 40),
        minimumSize: const Size(40, 40),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      onPressed: () async {
        if (await addDishToCart(context, dish) && context.mounted) {
          showSnack(context, '${dish.name} ajouté au panier');
        }
      },
      icon: inCart > 0
          ? Text(
              '$inCart',
              style: context.text.titleSmall!.copyWith(
                color: brand.onAccent,
                fontWeight: FontWeight.w800,
              ),
            )
          : const Icon(Icons.add),
    );
  }
}
