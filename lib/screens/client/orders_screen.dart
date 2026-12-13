import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/cart.dart';
import '../../theme/brand.dart';
import '../../utils/format.dart';
import '../../widgets/cart_actions.dart';
import '../../widgets/common.dart';
import '../../widgets/status_pots.dart';
import '../../widgets/zellige.dart';
import 'tracking_screen.dart';

/// Commandes en cours puis historique, avec « Commander à nouveau ».
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, required this.onBrowse});
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<AppState>().myOrders;
    final active = orders.where((o) => o.isActive).toList();
    final past = orders.where((o) => !o.isActive).toList();

    return Scaffold(
      appBar: DzAppBar(title: const Text('Mes commandes')),
      body: orders.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Aucune commande pour l’instant',
              message: 'Vos commandes et leur suivi apparaîtront ici.',
              action: FilledButton(
                onPressed: onBrowse,
                child: const Text('Voir les restaurants'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                if (active.isNotEmpty) ...[
                  _Heading('En cours'),
                  for (final o in active) _OrderCard(order: o),
                  const SizedBox(height: 16),
                ],
                if (past.isNotEmpty) ...[
                  _Heading('Historique'),
                  for (final o in past) _OrderCard(order: o),
                ],
              ],
            ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
    child: Text(text, style: context.text.titleLarge),
  );
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});
  final Order order;

  Future<void> _reorder(BuildContext context) async {
    final state = context.read<AppState>();
    final cart = context.read<Cart>();
    final restaurant = state.restaurantById(order.restaurantId);
    if (restaurant == null || !restaurant.open) {
      showSnack(context, '${order.restaurantName} est fermé pour le moment.');
      return;
    }
    if (!cart.isEmpty && cart.restaurant?.id != restaurant.id) {
      if (!await confirmNewCart(context, cart.restaurant!, restaurant)) return;
      cart.clear();
    }
    if (!context.mounted) return;
    var added = 0, missing = 0;
    for (final i in order.items) {
      final d = state.dishById(i.dishId);
      if (d != null && d.available) {
        cart.add(d, restaurant, i.quantity);
        added += i.quantity;
      } else {
        missing++;
      }
    }
    showSnack(
      context,
      missing == 0
          ? '${plural(added, 'plat ajouté', 'plats ajoutés')} au panier'
          : '${plural(added, 'plat ajouté', 'plats ajoutés')}, ${plural(missing, 'plat indisponible', 'plats indisponibles')}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final summary = order.items
        .map((i) => '${i.quantity}× ${i.name}')
        .join(', ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TrackingScreen(orderId: order.id),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        order.restaurantName,
                        style: context.text.titleMedium,
                      ),
                    ),
                    Text(
                      dirhams(order.totalCents),
                      style: context.text.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'N° ${order.id} · ${relativeDay(order.createdAt)} à ${timeOf(order.createdAt)} · ${plural(order.itemCount, 'article', 'articles')}',
                  style: context.text.bodySmall!.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium,
                ),
                const SizedBox(height: 14),
                if (order.isActive) ...[
                  StatusPots(order: order),
                  const SizedBox(height: 8),
                  Text(
                    '${trackingMessage(state, order)} Arrivée dans ${state.etaMinutes(order)} min.',
                    style: context.text.labelLarge!.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ] else
                  Row(
                    children: [
                      const KhatamCheck(size: 20),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          order.history[OrderStatus.livree] != null
                              ? 'Livrée à ${timeOf(order.history[OrderStatus.livree]!)}'
                              : 'Livrée',
                          style: context.text.labelLarge,
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _reorder(context),
                        icon: const Icon(Icons.replay, size: 18),
                        label: const Text('Recommander'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
