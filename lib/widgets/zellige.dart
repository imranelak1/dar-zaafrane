// Zellige : la céramique émaillée des murs marocains, dessinée en code.
//
// - [ZelligeWall] : le mur bleu Majorelle carrelé ton sur ton (étoiles à huit
//   branches, khatam, et petits losanges), assez discret pour que le texte
//   blanc posé dessus reste parfaitement lisible.
// - [ZelligeFrieze] : la frise colorée (bleu, vert cactus, citron) qui borde le
//   bas des en-têtes, comme le soubassement carrelé d'un riad.
// - [khatam] : la forme de l'étoile à huit branches, réutilisée par les étapes
//   de commande et les médaillons.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/brand.dart';

/// Étoile à huit branches (deux carrés superposés) : rayon intérieur
/// = cos 45° / cos 22,5° ≈ 0,765 du rayon extérieur.
StarBorder khatam({BorderSide side = BorderSide.none}) =>
    StarBorder(points: 8, innerRadiusRatio: 0.765, side: side);

/// Mur carrelé ton sur ton. À poser derrière un contenu (Stack / flexibleSpace).
class ZelligeWall extends StatelessWidget {
  const ZelligeWall({
    super.key,
    this.cell = 30,
    this.ground,
    this.tile,
    this.joint,
  });

  /// Taille d'un carreau (une étoile par carreau).
  final double cell;
  final Color? ground;
  final Color? tile;
  final Color? joint;

  @override
  Widget build(BuildContext context) {
    // Lu seulement si une couleur manque : le fond du cadre téléphone (hors
    // MaterialApp, donc sans thème) passe ses trois couleurs.
    final b = Theme.of(context).extension<Brand>();
    return RepaintBoundary(
      child: CustomPaint(
        painter: _WallPainter(
          cell: cell,
          ground: ground ?? b!.shell,
          tile: tile ?? b!.wallTile,
          joint: joint ?? b!.wallJoint,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _WallPainter extends CustomPainter {
  _WallPainter({
    required this.cell,
    required this.ground,
    required this.tile,
    required this.joint,
  });
  final double cell;
  final Color ground;
  final Color tile;
  final Color joint;

  @override
  void paint(Canvas canvas, Size size) {
    // Les carreaux des bords débordent : on coupe au cadre du mur.
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    final starFill = Paint()..color = tile;
    final jointPaint = Paint()
      ..color = joint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final diamondFill = Paint()..color = joint;
    final shape = khatam();
    final r = cell * 0.40;
    final d = cell * 0.13;

    for (var y = -cell; y < size.height + cell; y += cell) {
      for (var x = -cell; x < size.width + cell; x += cell) {
        // Étoile au centre du carreau.
        final c = Offset(x + cell / 2, y + cell / 2);
        final star = shape.getOuterPath(Rect.fromCircle(center: c, radius: r));
        // Variation d'émail : chaque carreau, cuit à la main, diffère un peu.
        final h =
            ((x / cell).round() * 73856093) ^ ((y / cell).round() * 19349663);
        final t = ((h.abs() % 7) - 3) / 100; // -3 % … +3 %
        starFill.color = t >= 0
            ? Color.lerp(tile, const Color(0xFFFFFFFF), t)!
            : Color.lerp(tile, joint, -t * 2)!;
        canvas.drawPath(star, starFill);
        canvas.drawPath(star, jointPaint);
        // Losange au coin du carreau, entre quatre étoiles.
        final corner = Offset(x, y);
        final diamond = Path()
          ..moveTo(corner.dx, corner.dy - d)
          ..lineTo(corner.dx + d, corner.dy)
          ..lineTo(corner.dx, corner.dy + d)
          ..lineTo(corner.dx - d, corner.dy)
          ..close();
        canvas.drawPath(diamond, diamondFill);
      }
    }
  }

  @override
  bool shouldRepaint(_WallPainter old) =>
      old.cell != cell ||
      old.ground != ground ||
      old.tile != tile ||
      old.joint != joint;
}

/// Frise de zellige colorée : étoiles bleues et vertes en alternance, losanges
/// citron entre elles, joints couleur émail.
class ZelligeFrieze extends StatelessWidget {
  const ZelligeFrieze({super.key, this.height = 16});
  final double height;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _FriezePainter(
              ground: b.friezeGround,
              a: b.friezeA,
              b: b.friezeB,
              c: b.friezeC,
              edge: b.friezeC, // bleu de joint le jour, bleu clair la nuit
            ),
          ),
        ),
      ),
    );
  }
}

class _FriezePainter extends CustomPainter {
  _FriezePainter({
    required this.ground,
    required this.a,
    required this.b,
    required this.c,
    required this.edge,
  });
  final Color ground;
  final Color a;
  final Color b;
  final Color c;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, Paint()..color = ground);
    final h = size.height;
    final step = h * 0.94; // les pointes des étoiles se touchent
    final r = h * 0.47;
    final d = h * 0.2;
    final shape = khatam();
    final cy = h / 2;
    var i = 0;
    for (var x = step / 2; x < size.width + step; x += step, i++) {
      final star = shape.getOuterPath(
        Rect.fromCircle(center: Offset(x, cy), radius: r),
      );
      canvas.drawPath(star, Paint()..color = i.isEven ? a : b);
      final dx = x + step / 2;
      final diamond = Path()
        ..moveTo(dx, cy - d)
        ..lineTo(dx + d, cy)
        ..lineTo(dx, cy + d)
        ..lineTo(dx - d, cy)
        ..close();
      canvas.drawPath(diamond, Paint()..color = c);
    }
    // Filets en bleu de joint en haut et en bas : la frise a un vrai bord.
    final line = Paint()
      ..color = edge
      ..strokeWidth = 1.75;
    canvas.drawLine(const Offset(0, 0.9), Offset(size.width, 0.9), line);
    canvas.drawLine(Offset(0, h - 0.9), Offset(size.width, h - 0.9), line);
  }

  @override
  bool shouldRepaint(_FriezePainter old) =>
      old.ground != ground ||
      old.a != a ||
      old.b != b ||
      old.c != c ||
      old.edge != edge;
}

/// AppBar de l'application : mur carrelé + frise en bas.
class DzAppBar extends StatelessWidget implements PreferredSizeWidget {
  const DzAppBar({super.key, this.title, this.actions, this.titleSpacing});

  final Widget? title;
  final List<Widget>? actions;
  final double? titleSpacing;

  static const double friezeHeight = 16;

  @override
  Size get preferredSize =>
      const Size.fromHeight(kToolbarHeight + friezeHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: title,
      actions: actions,
      titleSpacing: titleSpacing,
      flexibleSpace: const ZelligeWall(),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(friezeHeight),
        child: ZelligeFrieze(height: friezeHeight),
      ),
    );
  }
}

/// Médaillon étoilé pour une icône (états vides).
class KhatamMedallion extends StatelessWidget {
  const KhatamMedallion({super.key, required this.icon, this.size = 88});
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: c.primaryContainer,
        shape: khatam(
          side: BorderSide(color: c.primary.withValues(alpha: .35), width: 1.5),
        ),
      ),
      child: Icon(icon, size: size * 0.4, color: c.onPrimaryContainer),
    );
  }
}

/// Petite étoile de zellige pleine ou en contour : notes, puces de section.
class KhatamDot extends StatelessWidget {
  const KhatamDot({
    super.key,
    required this.size,
    required this.color,
    this.filled = true,
  });
  final double size;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: DecoratedBox(
      decoration: ShapeDecoration(
        color: filled ? color : null,
        shape: khatam(
          side: filled
              ? BorderSide.none
              : BorderSide(color: color, width: math.max(1.2, size / 16)),
        ),
      ),
    ),
  );
}

/// Étape terminée / commande livrée : étoile khatam vert cactus et coche.
class KhatamCheck extends StatelessWidget {
  const KhatamCheck({super.key, required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      KhatamDot(size: size, color: context.brand.star),
      Icon(
        Icons.check_rounded,
        size: size * 0.55,
        // Blanc sur cactus le jour, vert très foncé sur le cactus clair de nuit.
        color: context.colors.onTertiary,
      ),
    ],
  );
}
