import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/app_state.dart';
import '../../theme/brand.dart';
import '../../widgets/common.dart';
import '../../widgets/zellige.dart';

/// Noter et commenter un ou plusieurs plats reçus.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.dishIds, this.orderId});
  final List<String> dishIds;
  final int? orderId;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final Map<String, int> _ratings = {};
  final Map<String, TextEditingController> _comments = {};

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    for (final id in widget.dishIds) {
      final mine = state.myReviewFor(id);
      _ratings[id] = mine?.rating ?? 0;
      _comments[id] = TextEditingController(text: mine?.comment ?? '');
    }
  }

  @override
  void dispose() {
    for (final c in _comments.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool _saving = false;

  Future<void> _submit() async {
    if (_saving) return;
    final state = context.read<AppState>();
    final rated = widget.dishIds
        .where((id) => (_ratings[id] ?? 0) > 0)
        .toList();
    if (rated.isEmpty) {
      showSnack(context, 'Choisissez au moins une note avant de publier.');
      return;
    }
    setState(() => _saving = true);
    for (final id in rated) {
      final saved = await runMutation(
        context,
        () => state.submitReviewAsync(
          dishId: id,
          rating: _ratings[id]!,
          comment: _comments[id]!.text,
          orderId: widget.orderId,
        ),
      );
      if (!mounted) return;
      if (!saved) {
        setState(() => _saving = false);
        return;
      }
    }
    Navigator.of(context).pop();
    showSnack(
      context,
      rated.length > 1
          ? 'Merci ! Vos avis sont publiés.'
          : 'Merci ! Votre avis est publié.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final dishes = widget.dishIds
        .map(state.dishById)
        .whereType<Object>()
        .toList();
    return Scaffold(
      appBar: DzAppBar(
        title: Text(
          widget.dishIds.length > 1 ? 'Noter ma commande' : 'Mon avis',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(
            'Votre note aide les autres clients… et la cuisine.',
            style: context.text.bodyLarge!.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          for (final id in widget.dishIds)
            if (state.dishById(id) case final dish?)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: context.brand.hairline),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        DishImage(
                          image: dish.image,
                          label: dish.name,
                          width: 56,
                          height: 56,
                          radius: 28,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            dish.name,
                            style: context.text.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _StarPicker(
                      value: _ratings[id]!,
                      onChanged: (v) => setState(() => _ratings[id] = v),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _comments[id],
                      minLines: 2,
                      maxLines: 4,
                      maxLength: 280,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Commentaire (facultatif)',
                        hintText: 'Cuisson, portion, température à l’arrivée…',
                      ),
                    ),
                  ],
                ),
              ),
          if (dishes.isEmpty)
            const EmptyState(
              icon: Icons.no_meals_outlined,
              title: 'Plats retirés',
              message: 'Ces plats ne sont plus à la carte.',
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: _saving ? null : _submit,
            child: const Text('Publier'),
          ),
        ),
      ),
    );
  }
}

class _StarPicker extends StatelessWidget {
  const _StarPicker({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  static const _words = [
    '',
    'Décevant',
    'Moyen',
    'Bon',
    'Très bon',
    'Excellent',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 1; i <= 5; i++)
          IconButton(
            tooltip: '$i étoile${i > 1 ? 's' : ''} sur 5',
            isSelected: i <= value,
            onPressed: () => onChanged(i),
            icon: KhatamDot(
              size: 30,
              filled: false,
              color: context.colors.outline,
            ),
            selectedIcon: KhatamDot(size: 30, color: context.brand.star),
          ),
        const SizedBox(width: 8),
        // Le mot cède la place aux étoiles sur un écran étroit ou en grand texte.
        Flexible(
          child: Text(
            _words[value],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.labelLarge!.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
