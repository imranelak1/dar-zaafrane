// Présentation web : sur un écran d'ordinateur, l'application s'affiche dans
// un téléphone au centre du navigateur, comme sur l'appareil cible.
// Sur un vrai téléphone (ou une fenêtre étroite), elle occupe tout l'écran.
// Ajouter « ?cadre=non » à l'URL pour voir la mise en page tablette.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'zellige.dart';

class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});
  final Widget child;

  /// Taille logique de l'écran simulé (téléphone Android récent).
  static const Size screen = Size(412, 892);
  static const double bezel = 12;
  static const double statusBarHeight = 36;
  static const double gestureBarHeight = 20;

  static bool get _enabled =>
      kIsWeb && Uri.base.queryParameters['cadre'] != 'non';

  @override
  Widget build(BuildContext context) {
    final view = View.of(context);
    final base = MediaQuery.maybeOf(context) ?? MediaQueryData.fromView(view);
    if (!_enabled || base.size.width < 600) return child;

    final frame = Size(screen.width + bezel * 2, screen.height + bezel * 2);

    return MediaQuery(
      data: base,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Stack(
          children: [
            // Le navigateur devient un mur de zellige clair, ton sur ton.
            const Positioned.fill(
              child: ZelligeWall(
                cell: 64,
                ground: Color(0xFFE6E9F4),
                tile: Color(0xFFDCE0EF),
                joint: Color(0xFFCFD4E8),
              ),
            ),
            LayoutBuilder(
              builder: (context, c) {
                // Le téléphone garde sa taille réelle, et rétrécit seulement si
                // la fenêtre est trop basse.
                final scale = math.min(
                  1.0,
                  math.min(
                    (c.maxHeight - 48) / frame.height,
                    (c.maxWidth - 48) / frame.width,
                  ),
                );
                return Center(
                  child: SizedBox(
                    width: frame.width * scale,
                    height: frame.height * scale,
                    child: FittedBox(
                      child: SizedBox.fromSize(
                        size: frame,
                        child: _Device(base: base, child: child),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Device extends StatelessWidget {
  const _Device({required this.base, required this.child});
  final MediaQueryData base;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const inner = EdgeInsets.only(
      top: PhoneFrame.statusBarHeight,
      bottom: PhoneFrame.gestureBarHeight,
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Boutons latéraux (marche/arrêt, volume).
        const Positioned(right: -3, top: 168, child: _SideButton(height: 64)),
        const Positioned(right: -3, top: 260, child: _SideButton(height: 104)),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF111216),
              borderRadius: BorderRadius.circular(54),
              border: Border.all(color: const Color(0xFF2C2E36), width: 1.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x3316193A),
                  blurRadius: 60,
                  offset: Offset(0, 24),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(PhoneFrame.bezel),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(42),
                child: MediaQuery(
                  data: base.copyWith(
                    size: PhoneFrame.screen,
                    padding: inner,
                    viewPadding: inner,
                    viewInsets: EdgeInsets.zero,
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(child: child),
                      const Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        height: PhoneFrame.statusBarHeight,
                        child: IgnorePointer(child: _StatusBar()),
                      ),
                      const Positioned(
                        bottom: 7,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(child: _GesturePill()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SideButton extends StatelessWidget {
  const _SideButton({required this.height});
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: 4,
    height: height,
    decoration: BoxDecoration(
      color: const Color(0xFF26272D),
      borderRadius: BorderRadius.circular(2),
    ),
  );
}

/// Barre d'état Android : heure à gauche, caméra au centre, icônes à droite.
class _StatusBar extends StatefulWidget {
  const _StatusBar();

  @override
  State<_StatusBar> createState() => _StatusBarState();
}

class _StatusBarState extends State<_StatusBar> {
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 20),
      (_) => setState(() => _now = DateTime.now()),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const fg = Color(0xFFFFFFFF);
    final time =
        '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}';
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                time,
                style: const TextStyle(
                  fontFamily: 'Alexandria',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: fg,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
            // Caméra perforée.
            Container(
              width: 13,
              height: 13,
              decoration: BoxDecoration(
                color: const Color(0xFF0B0B0E),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF26272D), width: 1.5),
              ),
            ),
            const Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.signal_cellular_alt, size: 16, color: fg),
                  SizedBox(width: 4),
                  Icon(Icons.wifi, size: 16, color: fg),
                  SizedBox(width: 4),
                  Icon(Icons.battery_full, size: 16, color: fg),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Barre de navigation gestuelle : lisible sur fond bleu comme sur fond blanc.
class _GesturePill extends StatelessWidget {
  const _GesturePill();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 108,
      height: 5,
      decoration: BoxDecoration(
        color: const Color(0xE6FFFFFF),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: const Color(0x4016193A), width: 0.75),
      ),
    ),
  );
}
