import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/brand.dart';
import '../../widgets/common.dart';
import '../../widgets/zellige.dart';

/// Photos fournies avec l'app, proposées au restaurateur.
const _bundledPhotos = [
  'adana_kebab',
  'ayran',
  'baklava',
  'basbousa',
  'bowl_mediterraneen',
  'briouates',
  'chawarma',
  'chebakia',
  'cornes_gazelle',
  'couscous_legumes',
  'couscous_royal',
  'falafel',
  'fattouche',
  'ghriba',
  'harira',
  'hero_restaurant',
  'houmous',
  'jus_avocat',
  'jus_orange',
  'lablabi',
  'lahmacun',
  'limonade_menthe',
  'loukoumades',
  'makroud',
  'manakish',
  'mechouia',
  'mercimek',
  'moussaka',
  'msemen',
  'oranges_cannelle',
  'pastilla',
  'pide',
  'salade_grecque',
  'salade_marocaine',
  'salade_pois_chiches',
  'sfenj',
  'shakshuka',
  'soupe_lentilles',
  'souvlaki',
  'spanakopita',
  'taboule',
  'tajine_agneau',
  'tajine_kefta',
  'tajine_poulet',
  'the_menthe',
  'tzatziki',
  'zaalouk',
];

/// Formulaire d'ajout / modification d'un plat.
class DishEditor extends StatefulWidget {
  const DishEditor({super.key, this.dish});
  final Dish? dish;

  @override
  State<DishEditor> createState() => _DishEditorState();
}

class _DishEditorState extends State<DishEditor> {
  final _form = GlobalKey<FormState>();
  late final Dish? _d = widget.dish;
  late final _name = TextEditingController(text: _d?.name ?? '');
  late final _price = TextEditingController(
    text: _d == null
        ? ''
        : _d.priceCents % 100 == 0
        ? '${_d.priceCents ~/ 100}'
        : (_d.priceCents / 100).toStringAsFixed(2).replaceAll('.', ','),
  );
  late final _description = TextEditingController(text: _d?.description ?? '');
  late final _ingredients = TextEditingController(
    text: _d?.ingredients.join(', ') ?? '',
  );
  late final _url = TextEditingController(
    text: (_d?.image.startsWith('http') ?? false) ? _d!.image : '',
  );
  late DishCategory _category = _d?.category ?? DishCategory.plat;
  late String _image = _d?.image ?? 'assets/dishes/tajine_agneau.jpg';
  late bool _available = _d?.available ?? true;
  late bool _vegetarian = _d?.vegetarian ?? false;
  late bool _spicy = _d?.spicy ?? false;

  bool get _isNew => widget.dish == null;

  @override
  void dispose() {
    for (final c in [_name, _price, _description, _ingredients, _url]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _parsePrice(String s) {
    final v = double.tryParse(
      s
          .trim()
          .toUpperCase()
          .replaceAll('DH', '')
          .replaceAll(' ', '')
          .replaceAll(',', '.'),
    );
    if (v == null) return null;
    return (v * 100).round();
  }

  bool _saving = false;

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final state = context.read<AppState>();
    final image = _url.text.trim().startsWith('http')
        ? _url.text.trim()
        : _image;
    setState(() => _saving = true);
    final saved = await runMutation(
      context,
      () => state.saveDishAsync(
        Dish(
          id: widget.dish?.id ?? 'd-${DateTime.now().millisecondsSinceEpoch}',
          restaurantId:
              widget.dish?.restaurantId ?? state.myRestaurant?.id ?? 'riad',
          name: _name.text.trim(),
          category: _category,
          description: _description.text.trim(),
          ingredients: _ingredients.text
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList(),
          priceCents: _parsePrice(_price.text)!,
          image: image,
          available: _available,
          vegetarian: _vegetarian,
          spicy: _spicy,
        ),
      ),
    );
    if (!mounted) return;
    if (!saved) {
      setState(() => _saving = false);
      return;
    }
    Navigator.of(context).pop();
    showSnack(
      context,
      _isNew
          ? '${_name.text.trim()} ajouté à la carte'
          : 'Modifications enregistrées',
    );
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    return Scaffold(
      appBar: DzAppBar(
        title: Text(_isNew ? 'Nouveau plat' : 'Modifier le plat'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Center(
              child: DishImage(
                image: _url.text.trim().startsWith('http')
                    ? _url.text.trim()
                    : _image,
                label: _name.text.isEmpty ? 'nouveau plat' : _name.text,
                width: 140,
                height: 140,
                radius: 70,
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Nom du plat'),
              onChanged: (_) => setState(() {}),
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'Donnez un nom au plat.'
                  : null,
            ),
            const SizedBox(height: 16),
            Text('Catégorie', style: context.text.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in DishCategory.values)
                  ChoiceChip(
                    showCheckmark: false,
                    label: Text(c.singular),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]')),
              ],
              decoration: const InputDecoration(
                labelText: 'Prix',
                suffixText: 'DH',
                hintText: '85',
              ),
              validator: (v) {
                final p = _parsePrice(v ?? '');
                if (p == null) return 'Indiquez un prix, par exemple 85.';
                if (p <= 0) return 'Le prix doit être supérieur à 0.';
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Description'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Ajoutez une courte description.'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _ingredients,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Ingrédients',
                helperText:
                    'Séparés par des virgules : Agneau, Pruneaux, Amandes',
                helperMaxLines: 2,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Listez au moins un ingrédient.'
                  : null,
            ),
            const SizedBox(height: 24),
            Text('Photo', style: context.text.titleMedium),
            const SizedBox(height: 8),
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _bundledPhotos.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final path = 'assets/dishes/${_bundledPhotos[i]}.jpg';
                  final selected = _image == path && _url.text.trim().isEmpty;
                  return Semantics(
                    selected: selected,
                    button: true,
                    label: 'Photo ${i + 1}',
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() {
                        _image = path;
                        _url.clear();
                      }),
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected ? brand.accent : Colors.transparent,
                            width: 3,
                          ),
                        ),
                        child: DishImage(
                          image: path,
                          label: _bundledPhotos[i],
                          width: 64,
                          height: 64,
                          radius: 32,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _url,
              keyboardType: TextInputType.url,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Ou lien vers une photo (facultatif)',
                hintText: 'https://…',
              ),
              validator: (v) {
                final s = v?.trim() ?? '';
                if (s.isEmpty) return null;
                return Uri.tryParse(s)?.hasScheme == true
                    ? null
                    : 'Lien invalide.';
              },
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('En vente ce soir'),
              subtitle: const Text(
                'Désactivez pour afficher « Épuisé ce soir »',
              ),
              value: _available,
              onChanged: (v) => setState(() => _available = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Végétarien'),
              value: _vegetarian,
              onChanged: (v) => setState(() => _vegetarian = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Épicé'),
              value: _spicy,
              onChanged: (v) => setState(() => _spicy = v),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_isNew ? 'Ajouter à la carte' : 'Enregistrer'),
          ),
        ),
      ),
    );
  }
}
