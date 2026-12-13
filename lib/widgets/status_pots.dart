// Signature visuelle « les étoiles » : le statut de commande dessiné comme
// quatre étoiles de zellige (khatam) alignées sur le mur bleu Majorelle. Une
// étape franchie se remplit de citron ; l'étape en cours porte un liseré
// (vert cactus sur fond clair, blanc sur le mur) ; les étapes à venir ne sont
// que des contours.

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../state/app_state.dart';
import '../theme/brand.dart';
import '../utils/format.dart';
import 'zellige.dart';

class StatusPots extends StatelessWidget {
  const StatusPots({
    super.key,
    required this.order,
    this.large = false,
    this.onDark = false,
    this.showLabels = true,
    this.showTimes = false,
  });

  final Order order;
  final bool large;

  /// À poser sur une plaque bleu Majorelle.
  final bool onDark;
  final bool showLabels;

  /// Affiche l'heure de chaque étape franchie (rien ne disparaît).
  final bool showTimes;

  /// Progression continue de 0 (reçue) à 3 (livrée), pour remplir la ligne :
  /// pendant la livraison, elle suit le livreur sur son trajet.
  double _track(AppState state) {
    final c = state.courierOf(order);
    final ride = c == null
        ? 0.0
        : c.phase == CourierPhase.versClient
        ? c.progress
        : c.phase == CourierPhase.chezClient
        ? 1.0
        : 0.0;
    return switch (order.status) {
      OrderStatus.recue => 0,
      OrderStatus.enPreparation => 1,
      OrderStatus.enLivraison => 2 + ride.clamp(0, 1),
      OrderStatus.livree => 3,
    };
  }

  @override
  Widget build(BuildContext context) {
    final brand = context.brand;
    final track = _track(context.watch<AppState>());
    final reduce = MediaQuery.of(context).disableAnimations;
    final pot = large ? 36.0 : 20.0;
    final current = order.status.index;
    final doneLine = onDark ? brand.accent : brand.shell;
    // Sur le mur, contour clair (~5:1) pour rester lisible parmi les carreaux.
    final todoLine = onDark ? brand.onShellMuted : brand.pending;
    // Sur le mur, la rangée d'étoiles repose sur une bande unie : les étapes
    // ne se confondent pas avec les étoiles du carrelage.
    Widget lane(Widget child) => onDark
        ? DecoratedBox(
            decoration: ShapeDecoration(
              color: brand.shell,
              shape: const StadiumBorder(),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: child,
            ),
          )
        : child;
    final labelColor = onDark
        ? brand.onShellMuted
        : context.colors.onSurfaceVariant;
    final strong = onDark ? brand.onShell : context.colors.onSurface;
    // Anneau de l'étape en cours : vert cactus sur fond clair. Sur le mur bleu,
    // le cactus (#2F6B45) n'atteint que ~1,3:1 contre le Majorelle (#3445A8),
    // sous le minimum de 3:1 des éléments graphiques : on passe au blanc.
    final ring = onDark ? brand.onShell : brand.star;

    return Semantics(
      label:
          'Statut de la commande : ${order.status.label}. ${order.status.clientMessage}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          lane(
            SizedBox(
              height: pot + 6,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: track),
                duration: reduce
                    ? Duration.zero
                    : const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (_, track, _) => CustomPaint(
                  painter: _TrackPainter(
                    track: track,
                    done: doneLine,
                    todo: todoLine,
                    thickness: large ? 4 : 3,
                  ),
                  child: Row(
                    children: [
                      for (var i = 0; i < 4; i++)
                        Expanded(
                          child: Center(
                            child: _Pot(
                              size: pot,
                              state:
                                  i < current ||
                                      order.status == OrderStatus.livree
                                  ? _PotState.done
                                  : i == current
                                  ? _PotState.current
                                  : _PotState.todo,
                              fill: brand.accent,
                              ring: ring,
                              outline: todoLine,
                              background: onDark
                                  ? brand.shell
                                  : context.colors.surface,
                              check: brand.onAccent,
                              large: large,
                              reduce: reduce,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (showLabels) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                for (final s in OrderStatus.values)
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          s.shortLabel,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelSmall!.copyWith(
                            color: s == order.status ? strong : labelColor,
                            fontWeight: s == order.status
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                        if (showTimes)
                          Text(
                            order.history[s] == null
                                ? '—'
                                : timeOf(order.history[s]!),
                            textAlign: TextAlign.center,
                            style: context.text.labelSmall!.copyWith(
                              color: labelColor,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

enum _PotState { done, current, todo }

class _Pot extends StatelessWidget {
  const _Pot({
    required this.size,
    required this.state,
    required this.fill,
    required this.ring,
    required this.outline,
    required this.background,
    required this.check,
    required this.large,
    required this.reduce,
  });

  final double size;
  final _PotState state;
  final Color fill;
  final Color ring;
  final Color outline;
  final Color background;
  final Color check;
  final bool large;
  final bool reduce;

  @override
  Widget build(BuildContext context) {
    final filled = state != _PotState.todo;
    return AnimatedScale(
      scale: filled ? 1 : .82,
      duration: reduce ? Duration.zero : const Duration(milliseconds: 420),
      curve: Curves.easeOutBack,
      child: AnimatedContainer(
        duration: reduce ? Duration.zero : const Duration(milliseconds: 300),
        width: size,
        height: size,
        // Chaque étape est une étoile de zellige à huit branches (khatam).
        decoration: ShapeDecoration(
          color: filled ? fill : background,
          shape: khatam(
            side: BorderSide(
              color: switch (state) {
                _PotState.current => ring,
                _PotState.done => fill,
                _PotState.todo => outline,
              },
              width: state == _PotState.current ? (large ? 3 : 2.2) : 2,
            ),
          ),
        ),
        alignment: Alignment.center,
        child: large && state == _PotState.done
            ? Icon(Icons.check_rounded, size: size * .5, color: check)
            : null,
      ),
    );
  }
}

class _TrackPainter extends CustomPainter {
  _TrackPainter({
    required this.track,
    required this.done,
    required this.todo,
    required this.thickness,
  });
  final double track;
  final Color done;
  final Color todo;
  final double thickness;

  @override
  void paint(Canvas canvas, Size size) {
    final step = size.width / 4;
    final y = size.height / 2;
    final x0 = step / 2;
    final x3 = step * 3.5;
    final p = Paint()
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x0, y), Offset(x3, y), p..color = todo);
    canvas.drawLine(
      Offset(x0, y),
      Offset(x0 + step * track, y),
      p..color = done,
    );
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.track != track || old.done != done || old.todo != todo;
}
