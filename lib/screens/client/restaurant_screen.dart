import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/brand.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/dish_row.dart';
import '../../widgets/restaurant_card.dart';
import '../../widgets/zellige.dart';
import 'search_screen.dart';

/// La carte d'un restaurant, groupée par catégorie. La rangée de catégories
/// reste épinglée et suit le défilement : elle nomme toujours la section
/// parcourue.
class RestaurantScreen extends StatefulWidget {
  const RestaurantScreen({super.key, required this.restaurantId});
  final String restaurantId;

  @override
  State<RestaurantScreen> createState() => _RestaurantScreenState();
}

class _RestaurantScreenState extends State<RestaurantScreen> {
  final _scroll = ScrollController();
  final _sectionKeys = {for (final c in DishCategory.values) c: GlobalKey()};
  DishCategory? _current;
  bool _jumping = false;
  bool _collapsed = false;

  static const double _chipBarHeight = 64;
  static const double _expanded = 250;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_spy);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  double get _pinnedHeight =>
      MediaQuery.paddingOf(context).top +
      kToolbarHeight +
      DzAppBar.friezeHeight +
      _chipBarHeight;

  void _spy() {
    final collapsed = _scroll.offset > _expanded - kToolbarHeight - 60;
    if (collapsed != _collapsed) setState(() => _collapsed = collapsed);
    if (_jumping) return;
    DishCategory? current;
    for (final c in DishCategory.values) {
      final ctx = _sectionKeys[c]!.currentContext;
      if (ctx == null) continue;
      final top = (ctx.findRenderObject()! as RenderBox)
          .localToGlobal(Offset.zero)
          .dy;
      if (top <= _pinnedHeight + 24) current = c;
    }
    if (current != _current) setState(() => _current = current);
  }

  Future<void> _jumpTo(DishCategory c) async {
    final ctx = _sectionKeys[c]!.currentContext;
    if (ctx == null) return;
    final box = ctx.findRenderObject()! as RenderBox;
    final reveal = RenderAbstractViewport.of(box)
        .getOffsetToReveal(box, 0)
        .offset;
    final target = (reveal - _pinnedHeight + 4).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    setState(() => _current = c);
    _jumping = true;
    if (MediaQuery.of(context).disableAnimations) {
      _scroll.jumpTo(target);
    } else {
      await _scroll.animateTo(
        target,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    }
    _jumping = false;
  }

  void _openSearch() => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => SearchScreen(restaurantId: widget.restaurantId),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final brand = context.brand;
    final restaurant = state.restaurantById(widget.restaurantId);
    if (restaurant == null) {
      return Scaffold(
        appBar: DzAppBar(),
        body: const EmptyState(
          icon: Icons.storefront_outlined,
          title: 'Restaurant introuvable',
          message: 'Ce restaurant ne fait plus partie de la plateforme.',
        ),
      );
    }
    final dishes = state.dishesOf(restaurant.id);
    final categories = [
      for (final c in DishCategory.values)
        if (dishes.any((d) => d.category == c)) c,
    ];
    final current = _current ?? categories.firstOrNull;

    return Scaffold(
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: _expanded,
            // Le nom s'affiche en grand dans l'en-tête, puis passe dans la barre une fois repliée.
            title: AnimatedOpacity(
              opacity: _collapsed ? 1 : 0,
              duration: MediaQuery.of(context).disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              child: Text(restaurant.name),
            ),
            actions: [
              IconButton(
                tooltip: 'Rechercher dans la carte',
                icon: const Icon(Icons.search),
                onPressed: _openSearch,
              ),
            ],
            bottom: const PreferredSize(
              preferredSize: Size.fromHeight(DzAppBar.friezeHeight),
              child: ZelligeFrieze(height: DzAppBar.friezeHeight),
            ),
            // Le mur carrelé reste visible une fois l'en-tête replié
            // (FlexibleSpaceBar fait disparaître son propre fond).
            flexibleSpace: Stack(
              children: [
                const Positioned.fill(child: ZelligeWall()),
                FlexibleSpaceBar(
                  collapseMode: CollapseMode.pin,
                  background: Stack(
                    children: [
                      // La photo du restaurant se fond dans le mur carrelé.
                      Positioned.fill(
                        child: ShaderMask(
                          blendMode: BlendMode.dstIn,
                          shaderCallback: (rect) => const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                            stops: [0.0, 0.62],
                          ).createShader(rect),
                          child: Opacity(
                            opacity: .8,
                            child: Hero(
                              tag: 'cover-${restaurant.id}',
                              child: DishImage(
                                image: restaurant.cover,
                                label: restaurant.name,
                                radius: 0,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text(
                                restaurant.name,
                                style: context.text.headlineMedium!.copyWith(
                                  color: brand.onShell,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${restaurant.cuisine.label} · ${restaurant.priceText} · ${restaurant.tagline}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.bodyMedium!.copyWith(
                                  color: brand.onShellMuted,
                                ),
                              ),
                              const SizedBox(height: 10),
                              RestaurantMeta(
                                restaurant: restaurant,
                                onDark: true,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _ChipBar(
              height: _chipBarHeight,
              categories: categories,
              current: current,
              onSelect: _jumpTo,
              background: context.colors.surface,
              hairline: brand.hairline,
            ),
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _InfoStrip(restaurant: restaurant),
                for (final c in categories) ...[
                  _SectionHeader(
                    key: _sectionKeys[c],
                    title: c.label,
                    count: dishes.where((d) => d.category == c).length,
                  ),
                  for (final d in dishes.where((d) => d.category == c))
                    DishRow(dish: d),
                ],
                const SizedBox(height: 120),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Minimum de commande, distance, et l'état « fermé ».
class _InfoStrip extends StatelessWidget {
  const _InfoStrip({required this.restaurant});
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final muted = context.colors.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!restaurant.open)
          Container(
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: context.colors.errorContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Fermé pour le moment : vous pouvez consulter la carte, mais pas commander.',
              style: context.text.bodyMedium!.copyWith(
                color: context.colors.onErrorContainer,
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Text(
            'Minimum ${dirhams(restaurant.minOrderCents)} · ${state.distanceKm(restaurant).toStringAsFixed(1).replaceAll('.', ',')} km de chez vous · ${restaurant.address}',
            style: context.text.bodySmall!.copyWith(color: muted),
          ),
        ),
      ],
    );
  }
}

class _ChipBar extends SliverPersistentHeaderDelegate {
  _ChipBar({
    required this.height,
    required this.categories,
    required this.current,
    required this.onSelect,
    required this.background,
    required this.hairline,
  });

  final double height;
  final List<DishCategory> categories;
  final DishCategory? current;
  final ValueChanged<DishCategory> onSelect;
  final Color background;
  final Color hairline;

  @override
  double get minExtent => height;
  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: background,
        border: Border(
          bottom: BorderSide(
            color: overlapsContent || shrinkOffset > 0 ? hairline : background,
          ),
        ),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          for (final c in categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(c.label),
                selected: c == current,
                showCheckmark: false,
                onSelected: (_) => onSelect(c),
              ),
            ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_ChipBar old) =>
      old.current != current ||
      old.background != background ||
      old.categories.length != categories.length;
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({super.key, required this.title, required this.count});
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: KhatamDot(size: 14, color: context.colors.primary),
          ),
          Expanded(child: Text(title, style: context.text.headlineSmall)),
          Text(
            plural(count, 'plat', 'plats'),
            style: context.text.labelLarge!.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
