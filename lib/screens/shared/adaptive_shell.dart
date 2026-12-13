import 'package:material_ui/material_ui.dart';

import '../../theme/brand.dart';
import '../../widgets/zellige.dart';

class ShellDestination {
  const ShellDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badge,
  });
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  /// Texte du badge (ex. nombre d'articles), ou `null`.
  final String? badge;
}

/// Navigation Material adaptée à la largeur : barre du bas sur téléphone,
/// rail latéral sur tablette. Les onglets gardent leur état (IndexedStack).
class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({
    super.key,
    required this.index,
    required this.onSelect,
    required this.destinations,
    required this.pages,
    this.accessory,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final List<ShellDestination> destinations;
  final List<Widget> pages;

  /// Bandeau posé juste au-dessus de la barre de navigation (commande en cours).
  final Widget? accessory;

  /// Badge citron sur un onglet inactif ; encre sur citron quand l'onglet
  /// est sélectionné (son indicateur est déjà citron).
  Widget _icon(
    BuildContext context,
    ShellDestination d,
    IconData icon,
    bool selected,
  ) {
    if (d.badge == null) return Icon(icon);
    final brand = context.brand;
    return Badge(
      backgroundColor: selected ? brand.onAccent : brand.accent,
      textColor: selected ? brand.accent : brand.onAccent,
      label: Text(d.badge!),
      child: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 840;
    // Chaque onglet a son propre ScaffoldMessenger : un message s'affiche
    // au-dessus de la barre d'action de l'onglet, jamais par-dessus.
    final body = IndexedStack(
      index: index,
      children: [for (final p in pages) ScaffoldMessenger(child: p)],
    );

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            Stack(
              children: [
                const Positioned.fill(child: ZelligeWall()),
                NavigationRail(
                  backgroundColor: Colors.transparent,
                  selectedIndex: index,
                  onDestinationSelected: onSelect,
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'DZ',
                      style: context.text.titleLarge!.copyWith(
                        color: context.brand.onShell,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  destinations: [
                    for (final d in destinations)
                      NavigationRailDestination(
                        icon: _icon(context, d, d.icon, false),
                        selectedIcon: _icon(context, d, d.selectedIcon, true),
                        label: Text(d.label),
                      ),
                  ],
                ),
              ],
            ),
            Expanded(
              child: Column(
                children: [
                  Expanded(child: body),
                  ?accessory,
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?accessory,
          Stack(
            children: [
              const Positioned.fill(child: ZelligeWall()),
              NavigationBar(
                backgroundColor: Colors.transparent,
                selectedIndex: index,
                onDestinationSelected: onSelect,
                destinations: [
                  for (final d in destinations)
                    NavigationDestination(
                      icon: _icon(context, d, d.icon, false),
                      selectedIcon: _icon(context, d, d.selectedIcon, true),
                      label: d.label,
                      tooltip: d.label,
                    ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
