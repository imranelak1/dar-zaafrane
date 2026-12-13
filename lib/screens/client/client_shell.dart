import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../state/cart.dart';
import '../../theme/brand.dart';
import '../../widgets/status_pots.dart';
import '../../widgets/zellige.dart';
import '../shared/adaptive_shell.dart';
import '../shared/profile_screen.dart';
import 'cart_screen.dart';
import 'home_screen.dart';
import 'orders_screen.dart';
import 'tracking_screen.dart';

class ClientShell extends StatefulWidget {
  const ClientShell({super.key});

  @override
  State<ClientShell> createState() => _ClientShellState();
}

class _ClientShellState extends State<ClientShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final count = context.select<Cart, int>((c) => c.count);
    final active = context.select<AppState, Order?>((s) => s.myActiveOrder);
    // Bandeau de commande en cours, sauf sur l'onglet Commandes qui l'affiche déjà.
    context.watch<AppState>();

    return AdaptiveShell(
      index: _index,
      onSelect: _go,
      accessory: active != null && _index != 2
          ? _LiveOrderBar(order: active)
          : null,
      destinations: [
        const ShellDestination(
          label: 'Restaurants',
          icon: Icons.storefront_outlined,
          selectedIcon: Icons.storefront,
        ),
        ShellDestination(
          label: 'Panier',
          icon: Icons.shopping_bag_outlined,
          selectedIcon: Icons.shopping_bag,
          badge: count > 0 ? '$count' : null,
        ),
        ShellDestination(
          label: 'Commandes',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long,
          badge: active != null ? '1' : null,
        ),
        const ShellDestination(
          label: 'Profil',
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
        ),
      ],
      pages: [
        const HomeScreen(),
        CartScreen(onBrowse: () => _go(0)),
        OrdersScreen(onBrowse: () => _go(0)),
        ProfileScreen(onShowOrders: () => _go(2)),
      ],
    );
  }
}

/// La commande en cours, toujours à portée de pouce : les pots d'étapes
/// posés sur le mur bleu, juste au-dessus de la navigation.
class _LiveOrderBar extends StatelessWidget {
  const _LiveOrderBar({required this.order});
  final Order order;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final brand = context.brand;
    final eta = state.etaMinutes(order);
    return Stack(
      children: [
        const Positioned.fill(child: ZelligeWall()),
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TrackingScreen(orderId: order.id),
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: brand.onShell.withValues(alpha: .14),
                  ),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${order.restaurantName} · ${order.status.label}',
                          style: context.text.labelLarge!.copyWith(
                            color: brand.onShell,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        StatusPots(
                          order: order,
                          showLabels: false,
                          onDark: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Semantics(
                    label: 'Arrivée dans $eta minutes. Voir le suivi.',
                    excludeSemantics: true,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$eta',
                          style: context.text.headlineMedium!.copyWith(
                            color: brand.accent,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          'min',
                          style: context.text.labelLarge!.copyWith(
                            color: brand.onShellMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: brand.onShell),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
