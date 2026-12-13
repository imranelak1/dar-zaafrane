import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/brand.dart';
import '../../widgets/common.dart';
import '../../widgets/restaurant_card.dart';
import '../../widgets/zellige.dart';
import 'search_screen.dart';

enum _Sort { recommandes, note, rapides }

/// Photo qui représente chaque cuisine dans la rangée de l'accueil.
const _cuisinePhoto = {
  Cuisine.marocain: 'tajine_poulet',
  Cuisine.libanais: 'houmous',
  Cuisine.turc: 'pide',
  Cuisine.tunisien: 'mechouia',
  Cuisine.grec: 'salade_grecque',
  Cuisine.vegetarien: 'shakshuka',
  Cuisine.douceurs: 'basbousa',
};

/// Accueil client : tous les restaurants partenaires, filtrés par cuisine,
/// triés par note ou par rapidité.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scroll = ScrollController();
  Cuisine? _cuisine;
  _Sort _sort = _Sort.recommandes;
  bool _freeDelivery = false;
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final c = _scroll.offset > 120;
      if (c != _collapsed) setState(() => _collapsed = c);
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _openSearch() =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => const SearchScreen()));

  void _reset() => setState(() {
    _cuisine = null;
    _freeDelivery = false;
    _sort = _Sort.recommandes;
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final brand = context.brand;
    final address = state.currentUser?.address ?? '';

    var list = state.restaurants.where((r) {
      if (_cuisine != null && r.cuisine != _cuisine) return false;
      if (_freeDelivery && !r.freeDelivery) return false;
      return true;
    }).toList();
    switch (_sort) {
      case _Sort.recommandes:
        list.sort((a, b) => (a.open ? 0 : 1).compareTo(b.open ? 0 : 1));
      case _Sort.note:
        list.sort(
          (a, b) => state
              .restaurantRating(b.id)
              .compareTo(state.restaurantRating(a.id)),
        );
      case _Sort.rapides:
        list.sort(
          (a, b) =>
              state.deliveryWindow(a).$1.compareTo(state.deliveryWindow(b).$1),
        );
    }
    final open = state.restaurants.where((r) => r.open).length;

    return Scaffold(
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 214,
            title: AnimatedOpacity(
              opacity: _collapsed ? 1 : 0,
              duration: MediaQuery.of(context).disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              child: const Text('Dar Zaafrane'),
            ),
            actions: [
              if (_collapsed)
                IconButton(
                  tooltip: 'Rechercher',
                  icon: const Icon(Icons.search),
                  onPressed: _openSearch,
                ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(DzAppBar.friezeHeight),
              child: ZelligeFrieze(height: DzAppBar.friezeHeight),
            ),
            flexibleSpace: Stack(
              children: [
                const Positioned.fill(child: ZelligeWall()),
                FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  background: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.place_outlined,
                                size: 18,
                                color: brand.onShellMuted,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  address.isEmpty
                                      ? 'Ajoutez votre adresse dans le profil'
                                      : 'Livraison · ${address.split(',').first}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.labelLarge!.copyWith(
                                    color: brand.onShell,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            'Dar Zaafrane',
                            style: context.text.headlineMedium!.copyWith(
                              color: brand.onShell,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$open restaurants ouverts à Marrakech',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.bodyMedium!.copyWith(
                              color: brand.onShellMuted,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _SearchPill(onTap: _openSearch),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: _CuisineRow(
              selected: _cuisine,
              onSelect: (c) => setState(() => _cuisine = c),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                children: [
                  for (final s in _Sort.values)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        showCheckmark: false,
                        selected: _sort == s,
                        onSelected: (_) => setState(() => _sort = s),
                        label: Text(switch (s) {
                          _Sort.recommandes => 'Recommandés',
                          _Sort.note => 'Mieux notés',
                          _Sort.rapides => 'Plus rapides',
                        }),
                      ),
                    ),
                  FilterChip(
                    selected: _freeDelivery,
                    onSelected: (v) => setState(() => _freeDelivery = v),
                    label: const Text('Livraison offerte'),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: KhatamDot(size: 14, color: context.colors.primary),
                  ),
                  Expanded(
                    child: Text(
                      _cuisine == null ? 'Restaurants' : _cuisine!.label,
                      style: context.text.headlineSmall,
                    ),
                  ),
                  Text(
                    '${list.length} sur ${state.restaurants.length}',
                    style: context.text.labelLarge!.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (list.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 24),
                child: EmptyState(
                  icon: Icons.storefront_outlined,
                  title: 'Aucun restaurant',
                  message: 'Aucun restaurant ne correspond à ces filtres.',
                  action: OutlinedButton(
                    onPressed: _reset,
                    child: const Text('Retirer les filtres'),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
              sliver: SliverList.separated(
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: 16),
                itemBuilder: (_, i) => RestaurantCard(restaurant: list[i]),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Rechercher un restaurant, un plat ou un ingrédient',
      excludeSemantics: true,
      child: Material(
        color: context.brand.card,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Row(
              children: [
                const SizedBox(width: 18),
                Icon(Icons.search, color: context.colors.onSurfaceVariant),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Restaurant, plat, ingrédient…',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyLarge!.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Les cuisines en assiettes rondes ; l'étoile « Tout » remet le filtre à zéro.
class _CuisineRow extends StatelessWidget {
  const _CuisineRow({required this.selected, required this.onSelect});
  final Cuisine? selected;
  final ValueChanged<Cuisine?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 116,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 0),
        children: [
          _CuisineItem(
            label: 'Tout',
            selected: selected == null,
            onTap: () => onSelect(null),
            child: Container(
              color: context.colors.primaryContainer,
              alignment: Alignment.center,
              child: KhatamDot(size: 30, color: context.colors.primary),
            ),
          ),
          for (final c in Cuisine.values)
            _CuisineItem(
              label: c.label,
              selected: selected == c,
              onTap: () => onSelect(selected == c ? null : c),
              child: DishImage(
                image: 'assets/dishes/${_cuisinePhoto[c]}.jpg',
                label: c.label,
                radius: 0,
              ),
            ),
        ],
      ),
    );
  }
}

class _CuisineItem extends StatelessWidget {
  const _CuisineItem({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ring = selected ? context.colors.primary : Colors.transparent;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Cuisine : $label',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 78,
          child: Column(
            children: [
              Container(
                width: 62,
                height: 62,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: ring, width: 2.5),
                ),
                child: ClipOval(child: child),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium!.copyWith(
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  color: selected
                      ? context.colors.primary
                      : context.colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
