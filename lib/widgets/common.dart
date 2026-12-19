import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../theme/brand.dart';
import '../utils/format.dart';
import 'zellige.dart';

/// Photo d'un plat : asset local ou URL, avec repli lisible si l'image manque.
class DishImage extends StatelessWidget {
  const DishImage({
    super.key,
    required this.image,
    required this.label,
    this.width,
    this.height,
    this.radius = 12,
  });

  final String image;
  final String label;
  final double? width;
  final double? height;
  final double radius;

  bool get _isPlate => width != null && width == height && radius * 2 == width;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      color: context.colors.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.restaurant_outlined,
        color: context.colors.onSurfaceVariant,
      ),
    );
    final img = image.startsWith('http')
        ? Image.network(
            image,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback,
          )
        : Image.asset(
            image,
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback,
          );
    return Semantics(
      image: true,
      label: 'Photo : $label',
      excludeSemantics: true,
      child: _isPlate
          // Assiette ronde : un filet de 1 dp garde le cercle lisible même
          // quand la photo a un fond clair.
          ? DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: context.colors.outlineVariant),
              ),
              child: ClipOval(child: img),
            )
          : ClipRRect(borderRadius: BorderRadius.circular(radius), child: img),
    );
  }
}

/// « ★ 4,8 · 126 avis »
class RatingLabel extends StatelessWidget {
  const RatingLabel({
    super.key,
    required this.rating,
    required this.count,
    this.compact = false,
  });

  final double rating;
  final int count;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = context.text.labelMedium!.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    if (count == 0) return Text('Nouveau', style: style);
    return Semantics(
      label:
          'Note ${ratingText(rating)} sur 5, ${plural(count, 'avis', 'avis')}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          KhatamDot(size: 15, color: context.brand.star),
          const SizedBox(width: 2),
          Text(
            compact
                ? ratingText(rating)
                : '${ratingText(rating)} · ${plural(count, 'avis', 'avis')}',
            style: style.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Sélecteur de quantité − 2 + avec cibles tactiles de 48 dp.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 20,
    this.itemName = '',
  });

  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final String itemName;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: c.outlineVariant),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: value <= 1 && min == 0
                ? 'Retirer $itemName'
                : 'Diminuer la quantité',
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: Icon(
              value <= 1 && min == 0 ? Icons.delete_outline : Icons.remove,
            ),
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              semanticsLabel: 'Quantité $value',
              style: context.text.titleMedium!.copyWith(
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Augmenter la quantité',
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

/// État vide : icône, titre, explication et action éventuelle.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            KhatamMedallion(icon: icon),
            const SizedBox(height: 16),
            Text(
              title,
              style: context.text.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Text(
                message,
                style: context.text.bodyMedium!.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

/// Puce « Végétarien » / « Épicé ».
class DietTag extends StatelessWidget {
  const DietTag({super.key, required this.label, required this.icon});
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: context.colors.onSurfaceVariant),
        const SizedBox(width: 3),
        Text(
          label,
          style: context.text.labelSmall!.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// Ligne « libellé ........ montant » des récapitulatifs.
class AmountRow extends StatelessWidget {
  const AmountRow({
    super.key,
    required this.label,
    required this.cents,
    this.strong = false,
    this.negative = false,
  });
  final String label;
  final int cents;
  final bool strong;
  final bool negative;

  @override
  Widget build(BuildContext context) {
    final style = strong
        ? context.text.titleMedium!.copyWith(fontWeight: FontWeight.w700)
        : context.text.bodyMedium!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(
            negative ? '− ${dirhams(cents)}' : dirhams(cents),
            style: style.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
              color: negative ? context.brand.livree : null,
            ),
          ),
        ],
      ),
    );
  }
}

void showSnack(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      action: actionLabel == null
          ? null
          : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
    ),
  );
}

/// Les confirmations de succès attendent la réponse du service.
Future<bool> runMutation(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
    return true;
  } on AuthException catch (e) {
    if (context.mounted) showSnack(context, e.message);
    return false;
  }
}
