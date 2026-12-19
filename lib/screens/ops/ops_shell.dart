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
import '../client/tracking_screen.dart';
import '../shared/adaptive_shell.dart';
import '../shared/profile_screen.dart';

/// Opérations : la ville en direct. Tous les livreurs, toutes les courses,
/// et un bouton pour lancer une vague de commandes pendant la démo.
class OpsShell extends StatefulWidget {
  const OpsShell({super.key});

  @override
  State<OpsShell> createState() => _OpsShellState();
}

class _OpsShellState extends State<OpsShell> {
  int _index = 0;
  String? _selected;

  void _focus(Courier c) => setState(() {
    _selected = c.id;
    _index = 0;
  });

  @override
  Widget build(BuildContext context) {
    final active = context.select<AppState, int>((s) => s.activeOrders.length);
    return AdaptiveShell(
      index: _index,
      onSelect: (i) => setState(() => _index = i),
      destinations: [
        const ShellDestination(
          label: 'En direct',
          icon: Icons.map_outlined,
          selectedIcon: Icons.map,
        ),
        ShellDestination(
          label: 'Commandes',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long,
          badge: active > 0 ? '$active' : null,
        ),
        const ShellDestination(
          label: 'Livreurs',
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups,
        ),
        const ShellDestination(
          label: 'Profil',
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
        ),
      ],
      pages: [
        _LiveMap(
          selected: _selected,
          onSelect: (c) => setState(() => _selected = c?.id),
        ),
        const _OrdersList(),
        _FleetList(onFocus: _focus),
        const ProfileScreen(),
      ],
    );
  }
}

Future<void> _rush(BuildContext context) async {
  late final int n;
  try {
    n = await context.read<AppState>().spawnRushAsync();
  } on AuthException catch (e) {
    if (context.mounted) showSnack(context, e.message);
    return;
  }
  if (!context.mounted) return;
  showSnack(
    context,
    n == 0
        ? 'Aucun restaurant en pilote automatique n’est ouvert.'
        : '${plural(n, 'nouvelle commande', 'nouvelles commandes')} dans ${plural(n, 'restaurant', 'restaurants')} : regardez les livreurs partir.',
  );
}

class _LiveMap extends StatelessWidget {
  const _LiveMap({required this.selected, required this.onSelect});
  final String? selected;
  final ValueChanged<Courier?> onSelect;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final online = state.couriers
        .where((c) => c.phase != CourierPhase.horsLigne)
        .length;
    final busy = state.couriers.where((c) => c.phase.busy).length;
    final courier = state.courierById(selected);

    return Scaffold(
      appBar: DzAppBar(
        title: const Text('La ville en direct'),
        actions: [
          IconButton(
            tooltip: 'Lancer une vague de commandes',
            icon: const Icon(Icons.bolt),
            onPressed: () => _rush(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Counters(
            items: [
              ('$online/${state.couriers.length}', 'livreurs en ligne'),
              ('$busy', 'en course'),
              ('${state.activeOrders.length}', 'commandes actives'),
              ('${state.deliveredToday}', 'livrées aujourd’hui'),
            ],
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: FleetMap(
                    selectedCourierId: selected,
                    onCourierTap: (c) => onSelect(c.id == selected ? null : c),
                  ),
                ),
                const Positioned(left: 8, top: 8, child: _Legend()),
                if (courier != null)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: 34,
                    child: _CourierSheet(
                      courier: courier,
                      onClose: () => onSelect(null),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Counters extends StatelessWidget {
  const _Counters({required this.items});
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Container(
      decoration: BoxDecoration(
        color: brand.card,
        border: Border(bottom: BorderSide(color: brand.hairline)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      child: Row(
        children: [
          for (final (value, label) in items)
            Expanded(
              child: Semantics(
                label: '$value $label',
                excludeSemantics: true,
                child: Column(
                  children: [
                    Text(
                      value,
                      style: context.text.titleLarge!.copyWith(
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: context.text.labelSmall!.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    Widget row(Color c, String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
            ),
          ),
          const SizedBox(width: 6),
          Text(label, style: context.text.labelSmall),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 10, 6),
      decoration: BoxDecoration(
        color: brand.card.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: brand.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          row(brand.courierColor(CourierPhase.disponible), 'Disponible'),
          row(
            brand.courierColor(CourierPhase.versRestaurant),
            'Vers le restaurant',
          ),
          row(brand.courierColor(CourierPhase.versClient), 'En livraison'),
        ],
      ),
    );
  }
}

/// Fiche du livreur sélectionné sur la carte.
class _CourierSheet extends StatelessWidget {
  const _CourierSheet({required this.courier, required this.onClose});
  final Courier courier;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final brand = context.brand;
    final job = state.jobOf(courier);
    return Material(
      color: brand.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: brand.hairline),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 4, 12),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: brand.courierColor(courier.phase),
              foregroundColor: Colors.white,
              child: Icon(vehicleIcon(courier.vehicle)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${courier.name} · ${courier.vehicle.label}',
                    style: context.text.titleSmall,
                  ),
                  Text(
                    job == null
                        ? '${courier.phase.label} · ${kAreas[courier.area].name}'
                        : '${courier.phase.label} · n° ${job.id}, ${job.restaurantName} → ${kAreas[job.area].name}',
                    style: context.text.bodySmall!.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  if (job != null)
                    Text(
                      'Livraison dans ${state.etaMinutes(job)} min',
                      style: context.text.labelLarge!.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                ],
              ),
            ),
            if (job != null)
              IconButton(
                tooltip: 'Suivre la commande n° ${job.id}',
                icon: const Icon(Icons.open_in_new),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => TrackingScreen(orderId: job.id),
                  ),
                ),
              ),
            IconButton(
              tooltip: 'Fermer',
              icon: const Icon(Icons.close),
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}

class _OrdersList extends StatefulWidget {
  const _OrdersList();

  @override
  State<_OrdersList> createState() => _OrdersListState();
}

class _OrdersListState extends State<_OrdersList> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final list = state.allOrders
        .where((o) => _done ? !o.isActive : o.isActive)
        .toList();
    return Scaffold(
      appBar: DzAppBar(
        title: const Text('Commandes'),
        actions: [
          IconButton(
            tooltip: 'Lancer une vague de commandes',
            icon: const Icon(Icons.bolt),
            onPressed: () => _rush(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  showCheckmark: false,
                  selected: !_done,
                  onSelected: (_) => setState(() => _done = false),
                  label: Text('En cours (${state.activeOrders.length})'),
                ),
                ChoiceChip(
                  showCheckmark: false,
                  selected: _done,
                  onSelected: (_) => setState(() => _done = true),
                  label: const Text('Livrées'),
                ),
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? EmptyState(
                    icon: Icons.inbox_outlined,
                    title: 'Rien ici',
                    message: _done ? 'Aucune commande livrée pour l’instant.' : 'Aucune commande en cours. Lancez une vague de commandes.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _OpsOrderCard(order: list[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _OpsOrderCard extends StatelessWidget {
  const _OpsOrderCard({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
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
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'N° ${order.id} · ${order.restaurantName}',
                        style: context.text.titleMedium,
                      ),
                    ),
                    if (order.isActive)
                      Text(
                        '${state.etaMinutes(order)} min',
                        style: context.text.titleMedium!.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.w800,
                          fontFeatures: const [FontFeature.tabularFigures()],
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
                StatusPots(order: order, showLabels: false),
                const SizedBox(height: 8),
                Text(
                  trackingMessage(state, order),
                  style: context.text.labelLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FleetList extends StatelessWidget {
  const _FleetList({required this.onFocus});
  final ValueChanged<Courier> onFocus;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final brand = context.brand;
    return Scaffold(
      appBar: DzAppBar(title: const Text('Livreurs')),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: state.couriers.length,
        separatorBuilder: (_, _) => const Divider(indent: 76, endIndent: 16),
        itemBuilder: (_, i) {
          final c = state.couriers[i];
          final job = state.jobOf(c);
          return ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 4, 12, 4),
            leading: CircleAvatar(
              radius: 22,
              backgroundColor: brand.courierColor(c.phase),
              foregroundColor: Colors.white,
              child: Icon(vehicleIcon(c.vehicle)),
            ),
            title: Text(
              c.isBot ? c.name : '${c.name} (compte de démo)',
              style: context.text.titleSmall,
            ),
            subtitle: Text(
              job == null
                  ? '${c.phase.label} · ${kAreas[c.area].name}'
                  : '${c.phase.label} · n° ${job.id} · ${job.restaurantName}',
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  plural(c.deliveries, 'course', 'courses'),
                  style: context.text.labelLarge,
                ),
                Text(
                  ratingText(c.rating),
                  style: context.text.labelSmall!.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            onTap: c.phase == CourierPhase.horsLigne ? null : () => onFocus(c),
          );
        },
      ),
    );
  }
}
