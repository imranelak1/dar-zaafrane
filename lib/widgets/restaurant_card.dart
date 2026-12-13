import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../screens/client/restaurant_screen.dart';
import '../state/app_state.dart';
import '../theme/brand.dart';
import '../utils/format.dart';
import 'common.dart';
import 'live_map.dart';
import 'zellige.dart';

/// Note, délai et frais de livraison d'un restaurant, sur une ligne.
class RestaurantMeta extends StatelessWidget {
  const RestaurantMeta({
    super.key,
    required this.restaurant,
    this.onDark = false,
  });
  final Restaurant restaurant;

  /// Posé sur le mur bleu : texte blanc.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final brand = context.brand;
    final rating = state.restaurantRating(restaurant.id);
    final count = state.restaurantRatingCount(restaurant.id);
    final (lo, hi) = state.deliveryWindow(restaurant);
    final strong = onDark ? brand.onShell : context.colors.onSurface;
    final muted = onDark ? brand.onShellMuted : context.colors.onSurfaceVariant;
    final style = context.text.labelLarge!.copyWith(
      color: strong,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    Widget sep() => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text('·', style: style.copyWith(color: muted)),
    );

    return Semantics(
      label:
          'Note ${ratingText(rating)} sur 5, $count avis. Livraison en $lo à $hi minutes. '
          '${restaurant.freeDelivery ? 'Livraison offerte' : 'Frais de livraison ${dirhams(restaurant.deliveryFeeCents)}'}.',
      excludeSemantics: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 4,
        children: [
          KhatamDot(size: 14, color: onDark ? brand.onShell : brand.star),
          const SizedBox(width: 5),
          Text(
            ratingText(rating),
            style: style.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(' ($count)', style: style.copyWith(color: muted)),
          sep(),
          Text('$lo–$hi min', style: style),
          sep(),
          Text(
            restaurant.freeDelivery
                ? 'Livraison offerte'
                : 'Livraison ${dirhams(restaurant.deliveryFeeCents)}',
            style: style.copyWith(
              color: restaurant.freeDelivery && !onDark ? brand.star : strong,
              fontWeight: restaurant.freeDelivery ? FontWeight.w700 : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte d'un restaurant sur l'accueil : photo, médaillon, nom, infos.
class RestaurantCard extends StatelessWidget {
  const RestaurantCard({super.key, required this.restaurant});
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final closed = !restaurant.open;
    return Semantics(
      button: true,
      label:
          '${restaurant.name}, ${restaurant.cuisine.label}${closed ? ', fermé' : ''}',
      child: Material(
        color: brand.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: brand.hairline),
        ),
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => RestaurantScreen(restaurantId: restaurant.id),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  AspectRatio(
                    aspectRatio: 2.2,
                    child: ColorFiltered(
                      colorFilter: closed
                          ? const ColorFilter.mode(
                              Color(0xFF8A8A8A),
                              BlendMode.saturation,
                            )
                          : const ColorFilter.mode(
                              Color(0x00000000),
                              BlendMode.dst,
                            ),
                      child: Hero(
                        tag: 'cover-${restaurant.id}',
                        child: DishImage(
                          image: restaurant.cover,
                          label: restaurant.name,
                          radius: 0,
                        ),
                      ),
                    ),
                  ),
                  if (restaurant.freeDelivery && !closed)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _Badge(
                        text: 'Livraison offerte',
                        color: brand.star,
                        fg: context.colors.onTertiary,
                      ),
                    ),
                  if (closed)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: _Badge(
                        text: 'Fermé pour le moment',
                        color: context.colors.inverseSurface,
                        fg: context.colors.onInverseSurface,
                      ),
                    ),
                  // Le médaillon étoilé chevauche le bas de la photo.
                  Positioned(
                    left: 14,
                    bottom: -22,
                    child: ExcludeSemantics(
                      child: RestaurantPin(restaurant: restaurant, size: 48),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 28, 16, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      restaurant.name,
                      style: context.text.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${restaurant.cuisine.label} · ${restaurant.priceText} · ${restaurant.tagline}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall!.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    RestaurantMeta(restaurant: restaurant),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color, required this.fg});
  final String text;
  final Color color;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      text,
      style: context.text.labelMedium!.copyWith(
        color: fg,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
