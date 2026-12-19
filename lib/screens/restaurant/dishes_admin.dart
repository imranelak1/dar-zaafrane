import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/brand.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import 'dish_editor.dart';
import '../../widgets/zellige.dart';

/// Back-office : gestion de la carte (ajouter, modifier, épuiser, retirer).
class DishesAdmin extends StatelessWidget {
  const DishesAdmin({super.key});

  Future<void> _delete(BuildContext context, Dish dish) async {
    final state = context.read<AppState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Retirer « ${dish.name} » ?'),
        content: const Text(
          'Le plat disparaît de la carte. Les commandes passées restent intactes.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final index = state.indexOfDish(dish);
    final removed = await runMutation(
      context,
      () => state.deleteDishAsync(dish),
    );
    if (!context.mounted || !removed) return;
    showSnack(
      context,
      '${dish.name} retiré de la carte',
      actionLabel: 'Annuler',
      onAction: () =>
          runMutation(context, () => state.restoreDishAsync(dish, index)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final restaurant = state.myRestaurant;
    final dishes = restaurant == null
        ? const <Dish>[]
        : state.dishesOf(restaurant.id);

    return Scaffold(
      appBar: DzAppBar(title: const Text('La carte')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: context.brand.accent,
        foregroundColor: context.brand.onAccent,
        onPressed: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const DishEditor())),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un plat'),
      ),
      body: dishes.isEmpty
          ? const EmptyState(
              icon: Icons.no_meals_outlined,
              title: 'La carte est vide',
              message: 'Ajoutez votre premier plat avec le bouton ci-dessous.',
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 120),
              children: [
                for (final c in DishCategory.values)
                  if (dishes.any((d) => d.category == c)) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                      child: Text(
                        '${c.label} · ${dishes.where((d) => d.category == c).length}',
                        style: context.text.titleLarge,
                      ),
                    ),
                    for (final d in dishes.where((d) => d.category == c))
                      _AdminRow(dish: d, onDelete: () => _delete(context, d)),
                  ],
              ],
            ),
    );
  }
}

class _AdminRow extends StatelessWidget {
  const _AdminRow({required this.dish, required this.onDelete});
  final Dish dish;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    return Material(
      color: context.brand.card,
      child: InkWell(
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => DishEditor(dish: dish))),
        child: Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: context.brand.hairline)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 10, 8, 10),
          child: Row(
            children: [
              Opacity(
                opacity: dish.available ? 1 : .45,
                child: DishImage(
                  image: dish.image,
                  label: dish.name,
                  width: 56,
                  height: 56,
                  radius: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dish.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium!.copyWith(
                        decoration: dish.available
                            ? null
                            : TextDecoration.lineThrough,
                      ),
                    ),
                    Text(
                      '${dirhams(dish.priceCents)} · ${dish.available ? 'en vente' : 'épuisé'}',
                      style: context.text.bodySmall!.copyWith(
                        color: dish.available
                            ? context.colors.onSurfaceVariant
                            : context.colors.error,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              Tooltip(
                message: dish.available
                    ? 'Marquer épuisé'
                    : 'Remettre en vente',
                child: Switch(
                  value: dish.available,
                  onChanged: (_) => runMutation(
                    context,
                    () => state.toggleDishAvailabilityAsync(dish),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Retirer ${dish.name}',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
