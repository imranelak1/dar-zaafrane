import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

/// Jetons de marque « Majorelle » qui n'ont pas d'équivalent direct dans le
/// ColorScheme Material : le mur bleu, le citron de sélection, les statuts.
@immutable
class Brand extends ThemeExtension<Brand> {
  const Brand({
    required this.shell,
    required this.onShell,
    required this.onShellMuted,
    required this.accent,
    required this.onAccent,
    required this.hairline,
    required this.card,
    required this.star,
    required this.recue,
    required this.preparation,
    required this.livraison,
    required this.livree,
    required this.pending,
    required this.wallTile,
    required this.wallJoint,
    required this.friezeGround,
    required this.friezeA,
    required this.friezeB,
    required this.friezeC,
  });

  /// Mur bleu Majorelle : barre du haut, barre de navigation, plaques.
  final Color shell;
  final Color onShell;
  final Color onShellMuted;

  /// Citron : ce qui appartient à l'utilisateur en ce moment (sélection).
  final Color accent;
  final Color onAccent;

  /// Filets de séparation 1 px.
  final Color hairline;
  final Color card;

  /// Vert cactus : notes et succès.
  final Color star;

  // Une couleur par étape de commande.
  final Color recue;
  final Color preparation;
  final Color livraison;
  final Color livree;

  /// Contour d'une étape pas encore atteinte.
  final Color pending;

  // Zellige : carreaux ton sur ton du mur, joints, et frise colorée.
  final Color wallTile;
  final Color wallJoint;
  final Color friezeGround;
  final Color friezeA;
  final Color friezeB;

  /// Losanges de la frise (jamais citron : le citron reste « à vous »).
  final Color friezeC;

  Color statusColor(OrderStatus s) => switch (s) {
    OrderStatus.recue => recue,
    OrderStatus.enPreparation => preparation,
    OrderStatus.enLivraison => livraison,
    OrderStatus.livree => livree,
  };

  /// Couleur d'un livreur sur la carte, selon ce qu'il fait.
  Color courierColor(CourierPhase p) => switch (p) {
    CourierPhase.horsLigne => pending,
    CourierPhase.disponible => livree,
    CourierPhase.versRestaurant || CourierPhase.auRestaurant => preparation,
    CourierPhase.versClient || CourierPhase.chezClient => livraison,
  };

  /// Texte lisible posé sur la couleur d'un statut.
  Color onStatusColor(OrderStatus s) => switch (s) {
    _ => const Color(0xFFFFFFFF),
  };

  @override
  Brand copyWith() => this;

  @override
  Brand lerp(ThemeExtension<Brand>? other, double t) {
    if (other is! Brand) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return Brand(
      shell: l(shell, other.shell),
      onShell: l(onShell, other.onShell),
      onShellMuted: l(onShellMuted, other.onShellMuted),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      hairline: l(hairline, other.hairline),
      card: l(card, other.card),
      star: l(star, other.star),
      recue: l(recue, other.recue),
      preparation: l(preparation, other.preparation),
      livraison: l(livraison, other.livraison),
      livree: l(livree, other.livree),
      pending: l(pending, other.pending),
      wallTile: l(wallTile, other.wallTile),
      wallJoint: l(wallJoint, other.wallJoint),
      friezeGround: l(friezeGround, other.friezeGround),
      friezeA: l(friezeA, other.friezeA),
      friezeB: l(friezeB, other.friezeB),
      friezeC: l(friezeC, other.friezeC),
    );
  }
}

extension BrandContext on BuildContext {
  Brand get brand => Theme.of(this).extension<Brand>()!;
  ColorScheme get colors => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}
