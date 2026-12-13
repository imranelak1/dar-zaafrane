import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/brand.dart';
import '../../utils/format.dart';
import '../../widgets/cart_actions.dart';
import '../../widgets/common.dart';
import '../../widgets/zellige.dart';
import 'review_screen.dart';

/// Fiche plat : photo, prix, note, description, ingrédients, avis, ajout au panier.
class DishDetailScreen extends StatefulWidget {
  const DishDetailScreen({super.key, required this.dishId});
  final String dishId;

  @override
  State<DishDetailScreen> createState() => _DishDetailScreenState();
}

class _DishDetailScreenState extends State<DishDetailScreen> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final dish = state.dishById(widget.dishId);
    if (dish == null) {
      return Scaffold(
        appBar: DzAppBar(),
        body: const EmptyState(
          icon: Icons.no_meals_outlined,
          title: 'Plat retiré de la carte',
          message: 'Le restaurant a retiré ce plat. Revenez à la carte pour en choisir un autre.',
        ),
      );
    }
    final reviews = state.reviewsFor(dish.id);
    final rating = state.ratingOf(dish.id);
    final canReview = state.canReview(dish.id);
    final mine = state.myReviewFor(dish.id);
    final brand = context.brand;
    final wide = MediaQuery.sizeOf(context).width > 720;

    final photo = Hero(
      tag: 'dish-${dish.id}',
      child: DishImage(image: dish.image, label: dish.name, radius: 0),
    );

    final restaurant = state.restaurantById(dish.restaurantId);
    final details = <Widget>[
      Text(dish.name, style: context.text.headlineMedium),
      if (restaurant != null)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            'chez ${restaurant.name}',
            style: context.text.titleSmall!.copyWith(
              color: context.colors.primary,
            ),
          ),
        ),
      const SizedBox(height: 12),
      Row(
        children: [
          Text(
            dirhams(dish.priceCents),
            style: context.text.headlineSmall!.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 16),
          RatingLabel(rating: rating, count: reviews.length),
        ],
      ),
      if (dish.vegetarian || dish.spicy) ...[
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          children: [
            if (dish.vegetarian)
              const DietTag(label: 'Végétarien', icon: Icons.eco_outlined),
            if (dish.spicy)
              const DietTag(
                label: 'Épicé',
                icon: Icons.local_fire_department_outlined,
              ),
          ],
        ),
      ],
      const SizedBox(height: 20),
      Text(dish.description, style: context.text.bodyLarge),
      const SizedBox(height: 28),
      Text('Ingrédients', style: context.text.titleLarge),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final i in dish.ingredients)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: brand.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: brand.hairline),
              ),
              child: Text(i, style: context.text.labelLarge),
            ),
        ],
      ),
      const SizedBox(height: 32),
      Row(
        children: [
          Expanded(child: Text('Avis', style: context.text.titleLarge)),
          if (canReview)
            TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ReviewScreen(dishIds: [dish.id]),
                ),
              ),
              icon: Icon(
                mine == null ? Icons.rate_review_outlined : Icons.edit_outlined,
              ),
              label: Text(
                mine == null ? 'Donner mon avis' : 'Modifier mon avis',
              ),
            ),
        ],
      ),
      if (!canReview)
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Text(
            'Vous pourrez noter ce plat une fois qu’il vous aura été livré.',
            style: context.text.bodySmall!.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      const SizedBox(height: 8),
      if (reviews.isEmpty)
        Text(
          'Pas encore d’avis sur ce plat.',
          style: context.text.bodyMedium!.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        )
      else
        for (final r in reviews) _ReviewTile(review: r),
      const SizedBox(height: 24),
    ];

    return Scaffold(
      appBar: DzAppBar(
        title: Text(dish.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: SizedBox.expand(child: photo)),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(32),
                    children: details,
                  ),
                ),
              ],
            )
          : ListView(
              children: [
                AspectRatio(aspectRatio: 4 / 3, child: photo),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: details,
                  ),
                ),
              ],
            ),
      bottomNavigationBar: _AddBar(
        dish: dish,
        qty: _qty,
        onQty: (q) => setState(() => _qty = q),
      ),
    );
  }
}

class _AddBar extends StatelessWidget {
  const _AddBar({required this.dish, required this.qty, required this.onQty});
  final Dish dish;
  final int qty;
  final ValueChanged<int> onQty;

  bool _open(BuildContext context) =>
      context.watch<AppState>().restaurantById(dish.restaurantId)?.open ??
      false;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Container(
      decoration: BoxDecoration(
        color: brand.card,
        border: Border(top: BorderSide(color: brand.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: !dish.available || !_open(context)
              ? SizedBox(
                  height: 52,
                  child: Center(
                    child: Text(
                      dish.available
                          ? 'Restaurant fermé pour le moment'
                          : 'Épuisé ce soir',
                      style: context.text.titleMedium!.copyWith(
                        color: context.colors.error,
                      ),
                    ),
                  ),
                )
              : Row(
                  children: [
                    QuantityStepper(
                      value: qty,
                      min: 1,
                      onChanged: onQty,
                      itemName: dish.name,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: brand.accent,
                          foregroundColor: brand.onAccent,
                        ),
                        onPressed: () async {
                          final added = await addDishToCart(
                            context,
                            dish,
                            quantity: qty,
                          );
                          if (!added || !context.mounted) return;
                          Navigator.of(context).pop();
                          showSnack(
                            context,
                            '${plural(qty, 'plat ajouté', 'plats ajoutés')} au panier',
                          );
                        },
                        child: Text(
                          'Ajouter · ${dirhams(dish.priceCents * qty)}',
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});
  final Review review;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.brand.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(review.userName, style: context.text.titleSmall),
              ),
              Text(
                shortDate(review.date),
                style: context.text.labelSmall!.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Semantics(
            label: '${review.rating} étoiles sur 5',
            excludeSemantics: true,
            child: Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 3),
                    child: KhatamDot(
                      size: 16,
                      filled: i <= review.rating,
                      color: i <= review.rating
                          ? context.brand.star
                          : context.colors.outline,
                    ),
                  ),
              ],
            ),
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(review.comment, style: context.text.bodyMedium),
          ],
        ],
      ),
    );
  }
}
