import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../state/app_state.dart';
import '../../theme/brand.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/zellige.dart';

/// Back-office : codes promo (création, activation, suppression).
class PromosScreen extends StatelessWidget {
  const PromosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final restaurantId = state.myRestaurant?.id;
    final promos = restaurantId == null
        ? const <PromoCode>[]
        : state.promosOf(restaurantId);
    return Scaffold(
      appBar: DzAppBar(title: const Text('Codes promo')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: context.brand.accent,
        foregroundColor: context.brand.onAccent,
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add),
        label: const Text('Nouveau code'),
      ),
      body: promos.isEmpty
          ? const EmptyState(
              icon: Icons.local_offer_outlined,
              title: 'Aucun code promo',
              message: 'Créez un code pour offrir une remise aux clients de votre restaurant.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
              children: [
                for (final p in promos)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.code,
                                    style: context.text.titleMedium!.copyWith(
                                      letterSpacing: 1,
                                      decoration: p.active
                                          ? null
                                          : TextDecoration.lineThrough,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    p.description,
                                    style: context.text.bodyMedium!.copyWith(
                                      color: context.colors.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    [
                                      p.percent > 0
                                          ? '−${p.percent} %'
                                          : '−${dirhams(p.amountCents)}',
                                      if (p.minSubtotalCents > 0)
                                        'dès ${dirhams(p.minSubtotalCents)}',
                                      p.active ? 'actif' : 'inactif',
                                    ].join(' · '),
                                    style: context.text.labelMedium,
                                  ),
                                ],
                              ),
                            ),
                            Tooltip(
                              message: p.active ? 'Désactiver' : 'Activer',
                              child: Switch(
                                value: p.active,
                                onChanged: (_) => runMutation(
                                  context,
                                  () => state.togglePromoAsync(p),
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Supprimer ${p.code}',
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                final removed = await runMutation(
                                  context,
                                  () => state.deletePromoAsync(p),
                                );
                                if (!context.mounted || !removed) return;
                                showSnack(
                                  context,
                                  '${p.code} supprimé',
                                  actionLabel: 'Annuler',
                                  onAction: () => runMutation(
                                    context,
                                    () => state.savePromoAsync(p),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _edit(BuildContext context) async {
    final state = context.read<AppState>();
    final code = TextEditingController();
    final value = TextEditingController();
    final min = TextEditingController();
    final desc = TextEditingController();
    final key = GlobalKey<FormState>();
    var percent = true;
    var saving = false;
    String? submitError;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            0,
            20,
            MediaQuery.viewInsetsOf(ctx).bottom + 24,
          ),
          child: Form(
            key: key,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Nouveau code promo', style: ctx.text.titleLarge),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: code,
                    textCapitalization: TextCapitalization.characters,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Code',
                      hintText: 'PRINTEMPS15',
                    ),
                    validator: (v) {
                      final s = (v ?? '').trim().toUpperCase();
                      if (s.length < 4) return '4 caractères minimum.';
                      if (state.findPromo(s) != null) {
                        return 'Ce code existe déjà.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: true, label: Text('Pourcentage')),
                      ButtonSegment(value: false, label: Text('Montant fixe')),
                    ],
                    selected: {percent},
                    onSelectionChanged: (s) =>
                        setSheet(() => percent = s.first),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: value,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Valeur',
                      suffixText: percent ? '%' : 'DH',
                    ),
                    validator: (v) {
                      final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                      if (n == null || n <= 0) {
                        return 'Indiquez une valeur positive.';
                      }
                      if (percent && n > 90) return '90 % maximum.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: min,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Minimum de commande (facultatif)',
                      suffixText: 'DH',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: desc,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Description affichée au client',
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (submitError != null)
                    Text(
                      submitError!,
                      style: TextStyle(color: ctx.colors.error),
                    ),
                  FilledButton(
                    onPressed: saving
                        ? null
                        : () async {
                            if (saving || !key.currentState!.validate()) return;
                            setSheet(() {
                              saving = true;
                              submitError = null;
                            });
                            final v = double.parse(
                              value.text.replaceAll(',', '.'),
                            );
                            final m =
                                double.tryParse(
                                  min.text.replaceAll(',', '.'),
                                ) ??
                                0;
                            final c = code.text.trim().toUpperCase();
                            try {
                              await state.savePromoAsync(
                                PromoCode(
                                  code: c,
                                  restaurantId: state.myRestaurant?.id,
                                  percent: percent ? v.round() : 0,
                                  amountCents: percent ? 0 : (v * 100).round(),
                                  minSubtotalCents: (m * 100).round(),
                                  description: desc.text.trim().isEmpty
                                      ? (percent
                                            ? '${v.round()} % sur votre commande'
                                            : '${dirhams((v * 100).round())} offerts')
                                      : desc.text.trim(),
                                ),
                              );
                            } on AuthException catch (e) {
                              if (!ctx.mounted) return;
                              setSheet(() {
                                saving = false;
                                submitError = e.message;
                              });
                              return;
                            }
                            if (!ctx.mounted || !context.mounted) return;
                            Navigator.pop(ctx);
                            showSnack(context, 'Code $c créé');
                          },
                    child: const Text('Créer le code'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    for (final c in [code, value, min, desc]) {
      c.dispose();
    }
  }
}
