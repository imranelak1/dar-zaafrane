import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../shared/adaptive_shell.dart';
import '../shared/profile_screen.dart';
import 'dishes_admin.dart';
import 'orders_board.dart';
import 'promos_screen.dart';

class RestaurantShell extends StatefulWidget {
  const RestaurantShell({super.key});

  @override
  State<RestaurantShell> createState() => _RestaurantShellState();
}

class _RestaurantShellState extends State<RestaurantShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final mine = state.myRestaurant?.id;
    final waiting = state.allOrders
        .where((o) => o.restaurantId == mine && o.status == OrderStatus.recue)
        .length;
    return AdaptiveShell(
      index: _index,
      onSelect: (i) => setState(() => _index = i),
      destinations: [
        ShellDestination(
          label: 'Commandes',
          icon: Icons.receipt_long_outlined,
          selectedIcon: Icons.receipt_long,
          badge: waiting > 0 ? '$waiting' : null,
        ),
        const ShellDestination(
          label: 'Carte',
          icon: Icons.restaurant_menu_outlined,
          selectedIcon: Icons.restaurant_menu,
        ),
        const ShellDestination(
          label: 'Promos',
          icon: Icons.local_offer_outlined,
          selectedIcon: Icons.local_offer,
        ),
        const ShellDestination(
          label: 'Profil',
          icon: Icons.person_outline,
          selectedIcon: Icons.person,
        ),
      ],
      pages: const [
        OrdersBoard(),
        DishesAdmin(),
        PromosScreen(),
        ProfileScreen(),
      ],
    );
  }
}
