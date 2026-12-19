import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../data/routes.dart';
import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/brand.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/live_map.dart';
import '../../widgets/status_pots.dart';
import '../../widgets/zellige.dart';
import '../shared/adaptive_shell.dart';
import '../shared/profile_screen.dart';

/// Espace livreur : passer en ligne, accepter une course, la mener du
/// restaurant au client, voir ses gains.
class CourierShell extends StatefulWidget {
  const CourierShell({super.key});

  @override
  State<CourierShell> createState() => _CourierShellState();
}

class _CourierShellState extends State<CourierShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.myCourier;
    final offer = me == null ? null : state.offerFor(me);
    return AdaptiveShell(
      index: _index,
      onSelect: (i) => setState(() => _index = i),
      destinations: [
        ShellDestination(
          label: 'Courses',
          icon: Icons.delivery_dining_outlined,
          selectedIcon: Icons.delivery_dining,
          badge: offer != null ? '1' : null,
        ),
        const ShellDestination(
          label: 'Gains',
          icon: Icons.account_balance_wallet_outlined,
          selectedIcon: Icons.account_balance_wallet,
        ),
        const ShellDestination(
          label: 'Profil',
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
        ),
      ],
      pages: const [_CourierHome(), _CourierEarnings(), ProfileScreen()],
    );
  }
}

class _CourierHome extends StatelessWidget {
  const _CourierHome();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.myCourier;
    if (me == null) {
      return Scaffold(
        appBar: DzAppBar(title: const Text('Mes courses')),
        body: const EmptyState(
          icon: Icons.no_accounts_outlined,
          title: 'Compte livreur introuvable',
          message: 'Ce compte n’est rattaché à aucun livreur de la flotte.',
        ),
      );
    }
    final job = state.jobOf(me);
    final offer = state.offerFor(me);
    final online = me.phase != CourierPhase.horsLigne;
    final wide = MediaQuery.sizeOf(context).width >= 840;

    final panel = ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        if (job != null)
          _JobCard(courier: me, order: job)
        else if (offer != null)
          _OfferCard(order: offer)
        else if (online)
          const _Waiting()
        else
          _Offline(
            onGoOnline: () =>
                runMutation(context, () => state.setOnlineAsync(true)),
          ),
      ],
    );
    final map = FleetMap(
      onlyCourierId: me.id,
      highlightCourierId: me.id,
      showOffline: true,
    );

    return Scaffold(
      appBar: DzAppBar(title: const Text('Mes courses')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _OnlineBar(courier: me, busy: job != null),
          Expanded(
            child: wide
                ? Row(
                    children: [
                      Expanded(child: map),
                      SizedBox(width: 420, child: panel),
                    ],
                  )
                : Column(
                    children: [
                      SizedBox(height: 230, child: map),
                      Expanded(child: panel),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _OnlineBar extends StatelessWidget {
  const _OnlineBar({required this.courier, required this.busy});
  final Courier courier;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final brand = context.brand;
    final online = courier.phase != CourierPhase.horsLigne;
    return Container(
      decoration: BoxDecoration(
        color: brand.card,
        border: Border(bottom: BorderSide(color: brand.hairline)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
      child: MergeSemantics(
        child: Row(
          children: [
            KhatamDot(
              size: 16,
              color: online ? brand.star : context.colors.outline,
              filled: online,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    online ? 'En ligne' : 'Hors ligne',
                    style: context.text.titleMedium,
                  ),
                  Text(
                    busy
                        ? 'Course en cours : terminez-la avant de vous déconnecter.'
                        : online
                        ? '${courier.vehicle.label} · vous recevez les courses proches'
                        : 'Vous ne recevez pas de courses',
                    style: context.text.bodySmall!.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: online,
              onChanged: busy
                  ? null
                  : (value) =>
                        runMutation(context, () => state.setOnlineAsync(value)),
            ),
          ],
        ),
      ),
    );
  }
}

class _Offline extends StatelessWidget {
  const _Offline({required this.onGoOnline});
  final VoidCallback onGoOnline;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: EmptyState(
      icon: Icons.power_settings_new,
      title: 'Vous êtes hors ligne',
      message: 'Passez en ligne : les courses des restaurants proches vous seront proposées ici.',
      action: FilledButton(
        onPressed: onGoOnline,
        child: const Text('Passer en ligne'),
      ),
    ),
  );
}

class _Waiting extends StatelessWidget {
  const _Waiting();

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
          Text('En attente d’une course…', style: context.text.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Dès qu’un restaurant accepte une commande, elle vous est proposée. '
            'Vous avez ${kOfferWindow.round()} s pour l’accepter.',
            style: context.text.bodyMedium!.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              minHeight: 6,
              color: brand.shell,
              backgroundColor: brand.hairline,
              semanticsLabel: 'En attente d’une course',
            ),
          ),
        ],
      ),
    );
  }
}

/// Une course proposée : retrait, livraison, gain, compte à rebours.
class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final brand = context.brand;
    final restaurant = state.restaurantById(order.restaurantId)!;
    final me = state.myCourier!;
    final pickupKm = state.distanceKm(restaurant, me.area).toStringAsFixed(1);
    final dropKm = state.distanceKm(restaurant, order.area).toStringAsFixed(1);
    final left = order.offerRemaining.ceil();

    return Container(
      decoration: BoxDecoration(
        color: brand.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: brand.shell, width: 2),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Nouvelle course', style: context.text.titleLarge),
              ),
              Semantics(
                label: '$left secondes pour accepter',
                excludeSemantics: true,
                child: Text(
                  '$left s',
                  style: context.text.titleMedium!.copyWith(
                    color: context.colors.primary,
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (order.offerRemaining / kOfferWindow).clamp(0, 1),
              minHeight: 6,
              color: brand.shell,
              backgroundColor: brand.hairline,
              semanticsLabel: 'Temps restant pour accepter',
            ),
          ),
          const SizedBox(height: 16),
          _Stop(
            leading: RestaurantPin(restaurant: restaurant, size: 36),
            title: 'Retrait · ${restaurant.name}',
            subtitle: '${restaurant.address} · à $pickupKm km'.replaceAll(
              '.',
              ',',
            ),
          ),
          const SizedBox(height: 10),
          _Stop(
            leading: MapPin(
              icon: Icons.home_rounded,
              color: brand.star,
              label: 'Client',
              size: 36,
            ),
            title: 'Livraison · ${kAreas[order.area].name}',
            subtitle: '${order.address} · $dropKm km depuis le restaurant'
                .replaceAll('.', ','),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                dirhams(state.payoutFor(order)),
                style: context.text.headlineSmall!.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'de gain · ${plural(order.itemCount, 'article', 'articles')}'
                  '${order.payment == PaymentMethod.especes ? ' · espèces à encaisser' : ''}',
                  style: context.text.bodyMedium!.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(48, 52),
                  ),
                  onPressed: () => runMutation(
                    context,
                    () => state.declineOfferAsync(order),
                  ),
                  child: const Text('Refuser'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 52),
                  ),
                  onPressed: () async {
                    final ok = await runMutation(
                      context,
                      () => state.acceptOfferAsync(order),
                    );
                    if (!context.mounted || !ok) return;
                    showSnack(
                      context,
                      'Course n° ${order.id} acceptée : direction ${restaurant.name}.',
                    );
                  },
                  child: const Text('Accepter la course'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({
    required this.leading,
    required this.title,
    required this.subtitle,
  });
  final Widget leading;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(child: leading),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.titleSmall),
            Text(
              subtitle,
              style: context.text.bodySmall!.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// La course en cours, étape par étape.
class _JobCard extends StatelessWidget {
  const _JobCard({required this.courier, required this.order});
  final Courier courier;
  final Order order;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final brand = context.brand;
    final restaurant = state.restaurantById(order.restaurantId)!;
    final toRestaurant =
        courier.phase == CourierPhase.versRestaurant ||
        courier.phase == CourierPhase.auRestaurant;

    final (String headline, String detail) = switch (courier.phase) {
      CourierPhase.versRestaurant => (
        'Direction ${restaurant.name}',
        'Arrivée dans ${state.courierArrivalMinutes(order)} min · ${restaurant.address}',
      ),
      CourierPhase.auRestaurant => (
        order.ready
            ? 'Commande prête au comptoir'
            : 'La cuisine termine la commande',
        order.ready
            ? 'Vérifiez les ${plural(order.itemCount, 'article', 'articles')} puis confirmez le retrait.'
            : 'Patientez : le restaurant vous la remet dès qu’elle est prête.',
      ),
      CourierPhase.versClient => (
        'Direction ${order.customerName.split(' ').first}',
        'Arrivée dans ${state.etaMinutes(order)} min · ${order.address}',
      ),
      CourierPhase.chezClient => ('Arrivée chez le client', order.address),
      _ => ('', ''),
    };

    Widget? action;
    if (courier.phase == CourierPhase.auRestaurant && order.ready) {
      action = FilledButton.icon(
        onPressed: () async {
          final ok = await runMutation(
            context,
            () => state.confirmPickupAsync(order),
          );
          if (!context.mounted || !ok) return;
          showSnack(
            context,
            'Commande récupérée. Le client vous suit sur la carte.',
          );
        },
        icon: const Icon(Icons.shopping_bag_outlined),
        label: const Text('Commande récupérée'),
      );
    } else if (courier.phase == CourierPhase.chezClient) {
      action = FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: brand.star,
          foregroundColor: context.colors.onTertiary,
        ),
        onPressed: () async {
          final gain = state.payoutFor(order);
          final ok = await runMutation(
            context,
            () => state.confirmDeliveryAsync(order),
          );
          if (!context.mounted || !ok) return;
          showSnack(context, 'N° ${order.id} livrée. +${dirhams(gain)}');
        },
        icon: const Icon(Icons.task_alt),
        label: const Text('Commande livrée'),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: brand.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: brand.hairline),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            toRestaurant
                ? 'Étape 1 sur 2 · retrait'
                : 'Étape 2 sur 2 · livraison',
            style: context.text.labelLarge!.copyWith(
              color: context.colors.primary,
            ),
          ),
          const SizedBox(height: 4),
          Text(headline, style: context.text.titleLarge),
          const SizedBox(height: 2),
          Text(
            detail,
            style: context.text.bodyMedium!.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (courier.phase == CourierPhase.auRestaurant && !order.ready) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                minHeight: 6,
                color: brand.preparation,
                backgroundColor: brand.hairline,
                semanticsLabel: 'Préparation en cours',
              ),
            ),
          ],
          const SizedBox(height: 16),
          StatusPots(order: order, showLabels: true),
          const SizedBox(height: 16),
          Text(
            'N° ${order.id} · ${order.customerName} · ${plural(order.itemCount, 'article', 'articles')}',
            style: context.text.bodyMedium,
          ),
          if (order.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Note : ${order.note}',
                style: context.text.bodySmall!.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          const SizedBox(height: 4),
          Text(
            order.payment == PaymentMethod.especes
                ? 'À encaisser : ${dirhams(order.totalCents)} en espèces'
                : 'Déjà payée (carte test)',
            style: context.text.labelLarge,
          ),
          if (action != null) ...[
            const SizedBox(height: 16),
            SizedBox(height: 52, child: action),
          ],
        ],
      ),
    );
  }
}

class _CourierEarnings extends StatelessWidget {
  const _CourierEarnings();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.myCourier;
    final done = me == null ? const <Order>[] : state.deliveriesOf(me.id);
    final brand = context.brand;
    return Scaffold(
      appBar: DzAppBar(title: const Text('Gains')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          if (me != null)
            ClipRRect(
              child: Stack(
                children: [
                  const Positioned.fill(child: ZelligeWall(cell: 26)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Cette semaine',
                          style: context.text.labelLarge!.copyWith(
                            color: brand.onShellMuted,
                          ),
                        ),
                        Text(
                          dirhams(me.earningsCents),
                          style: context.text.displaySmall!.copyWith(
                            color: brand.onShell,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          '${plural(me.deliveries, 'course', 'courses')} · note ${ratingText(me.rating)}',
                          style: context.text.bodyMedium!.copyWith(
                            color: brand.onShell,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (done.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 24),
              child: EmptyState(
                icon: Icons.history,
                title: 'Aucune course terminée',
                message: 'Vos livraisons terminées s’afficheront ici.',
              ),
            )
          else
            for (final o in done)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                leading: const KhatamCheck(size: 26),
                title: Text('${o.restaurantName} → ${kAreas[o.area].name}'),
                subtitle: Text(
                  '${o.address}\n${o.history[OrderStatus.livree] == null ? '' : '${relativeDay(o.history[OrderStatus.livree]!)} à ${timeOf(o.history[OrderStatus.livree]!)}'}',
                ),
                isThreeLine: true,
                trailing: Text(
                  '+${dirhams(state.payoutFor(o))}',
                  style: context.text.labelLarge!.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
