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
import 'review_screen.dart';

/// Ce qui se passe maintenant, en une phrase, du point de vue du client.
String trackingMessage(AppState state, Order o) {
  final c = state.courierOf(o);
  final who = c?.firstName;
  switch (o.status) {
    case OrderStatus.recue:
      return '${o.restaurantName} doit confirmer votre commande.';
    case OrderStatus.enPreparation:
      if (c == null) {
        return o.ready
            ? 'Vos plats sont prêts. Nous cherchons un livreur à proximité.'
            : 'La cuisine prépare vos plats. Nous cherchons un livreur.';
      }
      if (c.phase == CourierPhase.auRestaurant) {
        return o.ready
            ? '$who récupère votre commande.'
            : '$who est au restaurant et attend vos plats.';
      }
      return o.ready
          ? 'Vos plats sont prêts. $who arrive au restaurant.'
          : 'La cuisine prépare vos plats. $who se rend au restaurant.';
    case OrderStatus.enLivraison:
      return c?.phase == CourierPhase.chezClient
          ? '$who est devant chez vous.'
          : '${who ?? 'Votre livreur'} est en route vers vous.';
    case OrderStatus.livree:
      return 'Commande livrée. Bon appétit !';
  }
}

/// Suivi de commande en temps réel : carte, livreur, ETA et étapes horodatées.
class TrackingScreen extends StatelessWidget {
  const TrackingScreen({
    super.key,
    required this.orderId,
    this.justPlaced = false,
  });
  final int orderId;
  final bool justPlaced;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final order = state.orderById(orderId);
    if (order == null) {
      return Scaffold(
        appBar: DzAppBar(),
        body: const EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Commande introuvable',
          message: 'Cette commande n’existe plus sur cet appareil.',
        ),
      );
    }
    final wide = MediaQuery.sizeOf(context).width > 840;
    final map = DeliveryMap(order: order);
    final panel = _Panel(order: order, justPlaced: justPlaced);

    return Scaffold(
      appBar: DzAppBar(title: Text('Commande n° ${order.id}')),
      body: wide
          ? Row(
              children: [
                Expanded(flex: 3, child: map),
                SizedBox(width: 420, child: panel),
              ],
            )
          : Column(
              children: [
                Expanded(flex: 5, child: map),
                Expanded(flex: 6, child: panel),
              ],
            ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.order, required this.justPlaced});
  final Order order;
  final bool justPlaced;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final brand = context.brand;
    final eta = state.etaMinutes(order);
    final delivered = order.status == OrderStatus.livree;
    final mine = order.userId == state.currentUser?.id;
    final reviewable = order.items
        .map((i) => i.dishId)
        .where((id) => state.dishById(id) != null)
        .toList();
    final courier = state.courierOf(order);
    final restaurant = state.restaurantById(order.restaurantId);
    final arrival = DateTime.now().add(Duration(minutes: eta));

    return Container(
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(top: BorderSide(color: brand.hairline)),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          if (justPlaced && order.status == OrderStatus.recue)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.colors.tertiaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: context.colors.onTertiaryContainer,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Commande envoyée au restaurant. Vous suivrez chaque étape ici.',
                        style: context.text.bodyMedium!.copyWith(
                          color: context.colors.onTertiaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          // Le fait suivant, en grand : l'heure d'arrivée.
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.status.label,
                      style: context.text.titleMedium!.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      trackingMessage(state, order),
                      style: context.text.bodyMedium,
                    ),
                    if (!delivered) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Arrivée prévue vers ${timeOf(arrival)}',
                        style: context.text.labelMedium!.copyWith(
                          color: context.colors.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!delivered)
                Semantics(
                  label: 'Arrivée estimée dans $eta minutes',
                  excludeSemantics: true,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '$eta',
                        style: context.text.displayMedium!.copyWith(
                          fontWeight: FontWeight.w800,
                          color: context.colors.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                          height: 1,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'min',
                        style: context.text.titleMedium!.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              else
                const KhatamCheck(size: 48),
            ],
          ),
          const SizedBox(height: 20),
          // Signature : les étoiles d'étapes posées sur le mur de zellige.
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                const Positioned.fill(child: ZelligeWall(cell: 26)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 16, 4, 14),
                  child: StatusPots(
                    order: order,
                    large: true,
                    showTimes: true,
                    onDark: true,
                  ),
                ),
              ],
            ),
          ),
          if (!delivered)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Démo : temps accéléré ×${kTimeScale.round()}, une course dure environ deux minutes.',
                textAlign: TextAlign.center,
                style: context.text.labelSmall!.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          if (delivered && mine && reviewable.isNotEmpty) ...[
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: brand.accent,
                foregroundColor: brand.onAccent,
              ),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      ReviewScreen(dishIds: reviewable, orderId: order.id),
                ),
              ),
              icon: KhatamDot(size: 18, filled: false, color: brand.onAccent),
              label: const Text('Noter mes plats'),
            ),
          ],
          const SizedBox(height: 24),
          if (courier != null)
            _CourierCard(order: order, courier: courier, delivered: delivered)
          else if (order.status == OrderStatus.enPreparation)
            const _SearchingCourier(),
          const SizedBox(height: 24),
          Text('Votre commande', style: context.text.titleLarge),
          if (restaurant != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Row(
                children: [
                  RestaurantPin(restaurant: restaurant, size: 34),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${restaurant.name} · ${restaurant.address}',
                      style: context.text.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          for (final i in order.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 32,
                    child: Text(
                      '${i.quantity}×',
                      style: context.text.bodyMedium!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Expanded(child: Text(i.name, style: context.text.bodyMedium)),
                  Text(
                    dirhams(i.totalCents),
                    style: context.text.bodyMedium!.copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(),
          ),
          AmountRow(label: 'Livraison', cents: order.deliveryFeeCents),
          if (order.discountCents > 0)
            AmountRow(
              label: 'Remise ${order.promoCode ?? ''}',
              cents: order.discountCents,
              negative: true,
            ),
          AmountRow(label: 'Total', cents: order.totalCents, strong: true),
          const SizedBox(height: 12),
          _InfoLine(icon: Icons.place_outlined, text: order.address),
          _InfoLine(
            icon: order.payment == PaymentMethod.carteTest
                ? Icons.credit_card_outlined
                : Icons.payments_outlined,
            text: order.payment == PaymentMethod.carteTest
                ? 'Carte test •••• ${order.cardLast4}'
                : order.payment.label,
          ),
          if (order.note.isNotEmpty)
            _InfoLine(icon: Icons.sticky_note_2_outlined, text: order.note),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: context.colors.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: context.text.bodyMedium)),
        ],
      ),
    );
  }
}

/// Le livreur : nom, véhicule, note, et ce qu'il fait maintenant.
class _CourierCard extends StatelessWidget {
  const _CourierCard({
    required this.order,
    required this.courier,
    required this.delivered,
  });
  final Order order;
  final Courier courier;
  final bool delivered;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: BoxDecoration(
        color: brand.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: brand.hairline),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: context.colors.primaryContainer,
            foregroundColor: context.colors.onPrimaryContainer,
            child: Icon(vehicleIcon(courier.vehicle)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  delivered
                      ? 'Livrée par ${courier.shortName}'
                      : 'Votre livreur : ${courier.shortName}',
                  style: context.text.titleSmall,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      courier.vehicle.label,
                      style: context.text.bodySmall!.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                    KhatamDot(size: 12, color: brand.star),
                    const SizedBox(width: 3),
                    Text(
                      ratingText(courier.rating),
                      style: context.text.bodySmall!.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!delivered)
            IconButton.filledTonal(
              tooltip: 'Appeler ${courier.firstName}',
              onPressed: () => showSnack(
                context,
                'Appel simulé (démo) : ${courier.firstName} décroche.',
              ),
              icon: const Icon(Icons.call_outlined),
            ),
        ],
      ),
    );
  }
}

class _SearchingCourier extends StatelessWidget {
  const _SearchingCourier();

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: brand.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: brand.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recherche d’un livreur à proximité…',
            style: context.text.titleSmall,
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              minHeight: 6,
              color: brand.shell,
              backgroundColor: brand.hairline,
              semanticsLabel: 'Recherche d’un livreur',
            ),
          ),
        ],
      ),
    );
  }
}
