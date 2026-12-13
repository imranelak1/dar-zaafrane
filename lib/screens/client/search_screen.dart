import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/brand.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/dish_row.dart';
import '../../widgets/live_map.dart';
import '../../widgets/zellige.dart';
import 'restaurant_screen.dart';

enum SortMode { pertinence, note, prixCroissant, prixDecroissant }

extension on SortMode {
  String get label => switch (this) {
    SortMode.pertinence => 'Pertinence',
    SortMode.note => 'Mieux notés',
    SortMode.prixCroissant => 'Prix croissant',
    SortMode.prixDecroissant => 'Prix décroissant',
  };
}

/// Recherche de restaurants (nom, cuisine) et de plats (nom, ingrédient),
/// filtres par catégorie et par note, tri. Avec [restaurantId], la recherche
/// se limite à la carte de ce restaurant.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.restaurantId});
  final String? restaurantId;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  DishCategory? _category;
  double _minRating = 0;
  bool _vegetarian = false;
  SortMode _sort = SortMode.pertinence;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  static String _fold(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[éèêë]'), 'e')
      .replaceAll(RegExp('[àâä]'), 'a')
      .replaceAll(RegExp('[îï]'), 'i')
      .replaceAll(RegExp('[ôö]'), 'o')
      .replaceAll(RegExp('[ùûü]'), 'u')
      .replaceAll('ç', 'c')
      .replaceAll('œ', 'oe')
      .replaceAll('’', "'");

  bool get _hasFilters => _category != null || _minRating > 0 || _vegetarian;

  void _reset() => setState(() {
    _category = null;
    _minRating = 0;
    _vegetarian = false;
    _sort = SortMode.pertinence;
  });

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final q = _fold(_query.text.trim());
    final scope = widget.restaurantId == null
        ? null
        : state.restaurantById(widget.restaurantId!);

    final restaurants = scope != null || q.isEmpty || _hasFilters
        ? const <Restaurant>[]
        : state.restaurants
              .where(
                (r) =>
                    _fold(r.name).contains(q) ||
                    _fold(r.cuisine.label).contains(q) ||
                    _fold(r.tagline).contains(q),
              )
              .toList();

    final pool = scope == null ? state.dishes : state.dishesOf(scope.id);
    var results = pool.where((d) {
      if (_category != null && d.category != _category) return false;
      if (_vegetarian && !d.vegetarian) return false;
      if (_minRating > 0 && state.ratingOf(d.id) < _minRating) return false;
      if (q.isEmpty) return true;
      return _fold(d.name).contains(q) ||
          d.ingredients.any((i) => _fold(i).contains(q));
    }).toList();

    switch (_sort) {
      case SortMode.pertinence:
        if (q.isNotEmpty) {
          // Les plats dont le nom correspond passent avant ceux trouvés par ingrédient.
          results.sort((a, b) {
            final an = _fold(a.name).contains(q) ? 0 : 1;
            final bn = _fold(b.name).contains(q) ? 0 : 1;
            return an.compareTo(bn);
          });
        }
      case SortMode.note:
        results.sort(
          (a, b) => state.ratingOf(b.id).compareTo(state.ratingOf(a.id)),
        );
      case SortMode.prixCroissant:
        results.sort((a, b) => a.priceCents.compareTo(b.priceCents));
      case SortMode.prixDecroissant:
        results.sort((a, b) => b.priceCents.compareTo(a.priceCents));
    }

    return Scaffold(
      appBar: DzAppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _query,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          style: context.text.titleMedium!.copyWith(
            color: context.brand.onShell,
          ),
          cursorColor: context.brand.accent,
          decoration: InputDecoration(
            hintText: scope == null
                ? 'Restaurant, plat, ingrédient'
                : 'Chez ${scope.name} : plat, ingrédient',
            hintStyle: context.text.titleMedium!.copyWith(
              color: context.brand.onShellMuted,
              fontWeight: FontWeight.w400,
            ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            suffixIcon: _query.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Effacer la recherche',
                    icon: Icon(Icons.close, color: context.brand.onShell),
                    onPressed: () => setState(_query.clear),
                  ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                for (final c in DishCategory.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(c.label),
                      selected: _category == c,
                      onSelected: (v) =>
                          setState(() => _category = v ? c : null),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              children: [
                for (final r in const [4.0, 4.5])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: KhatamDot(size: 16, color: context.brand.star),
                      label: Text('${ratingText(r)} et plus'),
                      selected: _minRating == r,
                      onSelected: (v) => setState(() => _minRating = v ? r : 0),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('Végétarien'),
                    selected: _vegetarian,
                    onSelected: (v) => setState(() => _vegetarian = v),
                  ),
                ),
                PopupMenuButton<SortMode>(
                  tooltip: 'Trier les résultats',
                  initialValue: _sort,
                  onSelected: (s) => setState(() => _sort = s),
                  itemBuilder: (_) => [
                    for (final s in SortMode.values)
                      CheckedPopupMenuItem(
                        value: s,
                        checked: s == _sort,
                        child: Text(s.label),
                      ),
                  ],
                  child: Chip(
                    avatar: const Icon(Icons.swap_vert, size: 18),
                    label: Text('Tri : ${_sort.label}'),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Text(
              q.isEmpty && !_hasFilters
                  ? (scope == null ? 'Tous les plats' : 'Toute la carte')
                  : plural(
                      results.length + restaurants.length,
                      'résultat',
                      'résultats',
                    ),
              style: context.text.labelLarge!.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty && restaurants.isEmpty
                ? EmptyState(
                    icon: Icons.search_off,
                    title: 'Aucun résultat',
                    message: q.isEmpty
                        ? 'Aucun plat ne correspond à ces filtres.'
                        : 'Rien pour « ${_query.text.trim()} ». Essayez un ingrédient, par exemple « agneau » ou « amandes ».',
                    action: _hasFilters
                        ? OutlinedButton(
                            onPressed: _reset,
                            child: const Text('Retirer les filtres'),
                          )
                        : null,
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 32),
                    children: [
                      for (final r in restaurants) _RestaurantResult(r),
                      if (restaurants.isNotEmpty && results.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                          child: Text('Plats', style: context.text.titleMedium),
                        ),
                      for (final d in results)
                        DishRow(dish: d, showRestaurant: scope == null),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _RestaurantResult extends StatelessWidget {
  const _RestaurantResult(this.restaurant);
  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final (lo, hi) = state.deliveryWindow(restaurant);
    return Material(
      color: context.brand.card,
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(20, 6, 16, 6),
        leading: RestaurantPin(restaurant: restaurant, size: 44),
        title: Text(restaurant.name, style: context.text.titleMedium),
        subtitle: Text(
          '${restaurant.cuisine.label} · ${ratingText(state.restaurantRating(restaurant.id))} · $lo–$hi min',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => RestaurantScreen(restaurantId: restaurant.id),
          ),
        ),
      ),
    );
  }
}
