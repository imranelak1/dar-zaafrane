import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/brand.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/live_map.dart';
import '../../widgets/status_pots.dart';
import '../../widgets/zellige.dart';

enum _Filter { aTraiter, enLivraison, livrees, toutes }

/// Back-office : le passe de la cuisine. Le restaurant accepte, prépare et
/// annonce « prête » ; un livreur de la flotte vient la chercher. Le client
/// voit chaque changement immédiatement.
class OrdersBoard extends StatefulWidget {
  const OrdersBoard({super.key});

  @override
  State<OrdersBoard> createState() => _OrdersBoardState();
}

class _OrdersBoardState extends State<OrdersBoard> {
  _Filter _filter = _Filter.aTraiter;

  bool _match(Order o) => switch (_filter) {
    _Filter.aTraiter =>
      o.status == OrderStatus.recue || o.status == OrderStatus.enPreparation,
    _Filter.enLivraison => o.status == OrderStatus.enLivraison,
    _Filter.livrees => o.status == OrderStatus.livree,
    _Filter.toutes => true,
  };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final restaurant = state.myRestaurant;
    final all = restaurant == null
        ? const <Order>[]
        : state.ordersOfRestaurant(restaurant.id);
    int n(OrderStatus s) => all.where((o) => o.status == s).length;
    final wide = MediaQuery.sizeOf(context).width >= 1000;

    return Scaffold(
      appBar: DzAppBar(title: Text(restaurant?.name ?? 'Commandes')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (restaurant != null) _ControlStrip(restaurant: restaurant),
          if (!wide)
            SizedBox(
              height: 60,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                children: [
                  for (final f in _Filter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        showCheckmark: false,
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                        label: Text(switch (f) {
                          _Filter.aTraiter =>
                            'À traiter (${n(OrderStatus.recue) + n(OrderStatus.enPreparation)})',
                          _Filter.enLivraison =>
                            'En livraison (${n(OrderStatus.enLivraison)})',
                          _Filter.livrees =>
                            'Livrées (${n(OrderStatus.livree)})',
                          _Filter.toutes => 'Toutes (${all.length})',
                        }),
                      ),
                    ),
                ],
              ),
            ),
          Expanded(
            child: wide
                // Sur tablette au passe : une colonne par statut.
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final s in OrderStatus.values)
                        Expanded(
                          child: _Column(
                            title: s.label,
                            color: context.brand.statusColor(s),
                            orders: all.where((o) => o.status == s).toList(),
                          ),
                        ),
                    ],
                  )
                : Builder(
                    builder: (context) {
                      final list = all.where(_match).toList();
                      if (list.isEmpty) {
                        return const EmptyState(
                          icon: Icons.inbox_outlined,
                          title: 'Rien ici',
                          message: 'Aucune commande dans cette liste pour le moment.',
                        );
                      }
                      return ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                        itemCount: list.length,
                        itemBuilder: (_, i) => KitchenOrderCard(order: list[i]),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({
    required this.title,
    required this.color,
    required this.orders,
  });
  final String title;
  final Color color;
  final List<Order> orders;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              KhatamDot(size: 14, color: color),
              const SizedBox(width: 8),
              Text(
                '$title · ${orders.length}',
                style: context.text.titleMedium,
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
            children: [
              if (orders.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                  child: Text(
                    'Aucune commande',
                    style: context.text.bodyMedium!.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              for (final o in orders) KitchenOrderCard(order: o, dense: true),
            ],
          ),
        ),
      ],
    );
  }
}

class KitchenOrderCard extends StatelessWidget {
  const KitchenOrderCard({super.key, required this.order, this.dense = false});
  final Order order;
  final bool dense;

  /// Où en est le livreur, vu de la cuisine.
  String? _courierLine(AppState state) {
    final c = state.courierOf(order);
    switch (order.status) {
      case OrderStatus.recue:
        return null;
      case OrderStatus.enPreparation:
        if (c == null) {
          return order.offeredTo != null
              ? 'Course proposée à un livreur…'
              : 'Recherche d’un livreur…';
        }
        final ready = order.ready ? ' · commande prête' : '';
        return c.phase == CourierPhase.versRestaurant
            ? '${c.shortName} (${c.vehicle.label.toLowerCase()}) arrive dans ${state.courierArrivalMinutes(order)} min$ready'
            : '${c.shortName} est au comptoir$ready';
      case OrderStatus.enLivraison:
        return 'En livraison avec ${c?.shortName ?? order.courierName} · chez le client dans ${state.etaMinutes(order)} min';
      case OrderStatus.livree:
        final at = order.history[OrderStatus.livree];
        return 'Livrée${at == null ? '' : ' à ${timeOf(at)}'} par ${order.courierName ?? 'un livreur'}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final age = DateTime.now().difference(order.createdAt).inMinutes;
    final courier = state.courierOf(order);
    final courierLine = _courierLine(state);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'N° ${order.id}',
                            style: context.text.titleMedium,
                          ),
                          TextSpan(
                            text:
                                '  ${timeOf(order.createdAt)}${order.isActive && age < 120 ? ' · il y a $age min' : ''}',
                            style: context.text.bodySmall!.copyWith(
                              color: context.colors.onSurfaceVariant,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                '${order.customerName} · ${order.address}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall!.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              for (final i in order.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2, right: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 30,
                        child: Text(
                          '${i.quantity}×',
                          style: context.text.titleSmall!.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(i.name, style: context.text.bodyMedium),
                      ),
                    ],
                  ),
                ),
              if (order.note.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 8),
                  child: Text(
                    'Note : ${order.note}',
                    style: context.text.bodySmall!.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              if (courierLine != null) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Row(
                    children: [
                      Icon(
                        courier == null
                            ? Icons.person_search_outlined
                            : vehicleIcon(courier.vehicle),
                        size: 18,
                        color: context.colors.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          courierLine,
                          style: context.text.labelLarge!.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: StatusPots(
                  order: order,
                  showTimes: !dense,
                  // En colonnes, l'en-tête de colonne nomme déjà le statut.
                  showLabels: !dense,
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      dirhams(order.totalCents),
                      style: context.text.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        order.payment == PaymentMethod.carteTest
                            ? 'Payée (carte test)'
                            : order.status == OrderStatus.livree
                            ? 'Payée en espèces'
                            : 'Espèces à encaisser',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall!.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (order.status == OrderStatus.recue ||
                  (order.status == OrderStatus.enPreparation &&
                      !order.ready)) ...[
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: () async {
                        if (order.status == OrderStatus.recue) {
                          final ok = await runMutation(
                            context,
                            () => state.acceptOrderAsync(order),
                          );
                          if (!context.mounted || !ok) return;
                          showSnack(
                            context,
                            'N° ${order.id} acceptée : préparation lancée, un livreur est appelé.',
                          );
                        } else {
                          final ok = await runMutation(
                            context,
                            () => state.markReadyAsync(order),
                          );
                          if (!context.mounted || !ok) return;
                          showSnack(
                            context,
                            'N° ${order.id} prête. ${courier?.firstName ?? 'Le livreur'} la récupère au comptoir.',
                          );
                        }
                      },
                      child: Text(
                        order.status == OrderStatus.recue
                            ? 'Accepter la commande'
                            : 'Commande prête',
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Ouvert / fermé et pilote automatique : les deux réglages du service.
class _ControlStrip extends StatelessWidget {
  const _ControlStrip({required this.restaurant});
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final brand = context.brand;
    Widget toggle({
      required String label,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) => MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: context.text.labelLarge),
          const SizedBox(width: 6),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: brand.card,
        border: Border(bottom: BorderSide(color: brand.hairline)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          toggle(
            label: restaurant.open ? 'Ouvert' : 'Fermé',
            value: restaurant.open,
            onChanged: (v) async {
              final ok = await runMutation(
                context,
                () => state.setRestaurantOpenAsync(restaurant, v),
              );
              if (!context.mounted || !ok) return;
              showSnack(
                context,
                v
                    ? '${restaurant.name} est ouvert : les clients peuvent commander.'
                    : '${restaurant.name} est fermé : la carte reste visible.',
              );
            },
          ),
          Tooltip(
            message: 'Démo : accepte et prépare les commandes sans vous',
            child: toggle(
              label: 'Pilote automatique',
              value: restaurant.autoPilot,
              onChanged: (v) => runMutation(
                context,
                () => state.setAutoPilotAsync(restaurant, v),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
