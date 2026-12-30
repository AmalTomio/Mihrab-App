import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../app/theme/mihrab_icons.dart';
import '../../../../app/theme/mihrab_theme.dart';
import '../../../../core/l10n/language_view_model.dart';
import '../../../qibla/domain/qibla_math.dart';

// The compass only displays a reading supplied by the Qibla feature.
// Both angles are in degrees, clockwise from the same (true) north.
//
// Three honest modes:
// - available: live heading, needle = bearing - heading (moves with the phone).
// - northUp: no usable heading; a STATIC pointer at the bearing on a north-up dial.
// - unavailable: no bearing at all, so no pointer.
class QiblaReading {
  const QiblaReading.unavailable() : bearing = null, deviceHeading = null;

  const QiblaReading.northUp({required double this.bearing})
    : deviceHeading = null;

  const QiblaReading.available({
    required double this.bearing,
    required double this.deviceHeading,
  });

  final double? bearing;
  final double? deviceHeading;

  // Live needle angle in degrees [0, 360), or null when not live.
  double? get needleDegrees {
    final target = bearing;
    final heading = deviceHeading;
    if (target == null ||
        heading == null ||
        !target.isFinite ||
        !heading.isFinite) {
      return null;
    }
    return normalizeDegrees(target - heading);
  }

  // Live needle angle in radians (kept for callers that want radians).
  double? get needleAngle {
    final degrees = needleDegrees;
    return degrees == null ? null : degrees * math.pi / 180;
  }

  // Fixed bearing for the static north-up pointer, or null.
  double? get northUpDegrees {
    final target = bearing;
    return deviceHeading == null && target != null && target.isFinite
        ? normalizeDegrees(target)
        : null;
  }
}

class QiblaCompass extends StatelessWidget {
  const QiblaCompass({
    super.key,
    this.reading = const QiblaReading.unavailable(),
    this.onOpen,
    this.caption,
    this.showCaption = true,
    this.shortLabel,
    this.mini = false,
    this.aligned = false,
  });

  final QiblaReading reading;
  final VoidCallback? onOpen;

  // Text under the dial when there is no live arrow (for example the bearing
  // from north). Defaults to the "No direction" text.
  final String? caption;
  final bool showCaption;

  // When set, the only line under the dial (mini view): replaces title+caption.
  final String? shortLabel;

  // Compact Prayer-header dial: smaller, and shows only [shortLabel] (if any).
  final bool mini;

  // Lights the ring green. The caller passes the view model's hysteresis state.
  final bool aligned;

  // Live needle, static north-up pointer, or the plain Kaaba glyph.
  Widget _needleLayer(BuildContext context, double? live) {
    final gold = context.resolve(MihrabTheme.compassDetail);
    final face = context.resolve(MihrabTheme.compassFace);
    final fixed = reading.northUpDegrees;
    if (live != null) {
      return _LiveNeedle(degrees: live, color: gold, outline: face);
    }
    if (fixed != null) {
      return SizedBox.expand(
        child: CustomPaint(
          painter: QiblaNeedlePainter(
            degrees: fixed,
            color: gold,
            outline: face,
            northUp: true,
          ),
        ),
      );
    }
    return const Center(
      child: MihrabIcon(MihrabGlyph.qibla, color: MihrabTheme.compassDetail),
    );
  }

  @override
  Widget build(BuildContext context) {
    final angle = reading.needleDegrees;
    final secondary = context.resolve(MihrabTheme.secondaryText);
    final compass = Semantics(
      container: true,
      label: aligned
          ? context.l10n.qiblaCompassAligned
          : angle == null
          ? (caption == null
                ? context.l10n.qiblaCompassUnavailable
                : context.l10n.qiblaCompassCaption(caption!))
          : context.l10n.qiblaCompassAvailable,
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox.square(
            dimension: mini
                ? MihrabTheme.miniCompassDiameter
                : MihrabTheme.compassDiameter,
            // Fades the ring in and out; instant with Reduce Motion.
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: aligned ? 1 : 0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              builder: (context, glow, child) => CustomPaint(
                painter: CompassDialPainter(
                  face: context.resolve(MihrabTheme.compassFace),
                  rim: context.resolve(MihrabTheme.compassRim),
                  detail: context.resolve(MihrabTheme.compassDetail),
                  glowColor: context.resolve(MihrabTheme.compassAligned),
                  glow: glow,
                ),
                child: child,
              ),
              child: _needleLayer(context, angle),
            ),
          ),
          if (mini) ...[
            if (shortLabel != null) ...[
              const SizedBox(height: 2),
              Text(
                shortLabel!,
                textAlign: TextAlign.center,
                style: MihrabTheme.detail.copyWith(color: secondary),
              ),
            ],
          ] else if (showCaption && shortLabel != null) ...[
            const SizedBox(height: MihrabTheme.space4),
            Text(
              shortLabel!,
              textAlign: TextAlign.center,
              style: MihrabTheme.detail.copyWith(
                color: context.resolve(MihrabTheme.text),
              ),
            ),
          ] else if (showCaption) ...[
            const SizedBox(height: MihrabTheme.space4),
            Text(
              context.l10n.qiblaTitle,
              textAlign: TextAlign.center,
              style: MihrabTheme.heading.copyWith(
                color: context.resolve(MihrabTheme.text),
              ),
            ),
            if (angle == null)
              Text(
                caption ?? context.l10n.qiblaNoDirection,
                textAlign: TextAlign.center,
                style: MihrabTheme.detail.copyWith(color: secondary),
              ),
          ],
        ],
      ),
    );

    // With an action the whole dial is one tap target; otherwise it is read-only.
    final open = onOpen;
    return open == null
        ? compass
        : CupertinoButton(
            minimumSize: const Size.square(MihrabTheme.touchTarget),
            padding: EdgeInsets.zero,
            pressedOpacity: MihrabTheme.pressedOpacity,
            onPressed: open,
            child: compass,
          );
  }
}

// Holds an unwrapped angle so the needle animates along the SHORTEST arc
// (359 -> 1 moves +2 degrees, not -358). Instant with Reduce Motion.
class _LiveNeedle extends StatefulWidget {
  const _LiveNeedle({
    required this.degrees,
    required this.color,
    required this.outline,
  });

  final double degrees;
  final Color color;
  final Color outline;

  @override
  State<_LiveNeedle> createState() => _LiveNeedleState();
}

class _LiveNeedleState extends State<_LiveNeedle> {
  late double _unwrapped = widget.degrees;

  @override
  void didUpdateWidget(_LiveNeedle oldWidget) {
    super.didUpdateWidget(oldWidget);
    _unwrapped = unwrapAngle(_unwrapped, widget.degrees);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: _unwrapped),
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 200),
      builder: (context, value, _) => SizedBox.expand(
        child: CustomPaint(
          painter: QiblaNeedlePainter(
            degrees: value,
            color: widget.color,
            outline: widget.outline,
          ),
        ),
      ),
    );
  }
}

// The Qibla needle: a bold arrow from the centre toward the rim. [degrees] is
// clockwise from the top of the dial. When [northUp] it is drawn hollow with
// an "N" mark at the top, so it cannot be mistaken for a live arrow.
class QiblaNeedlePainter extends CustomPainter {
  const QiblaNeedlePainter({
    required this.degrees,
    required this.color,
    required this.outline,
    this.northUp = false,
  });

  final double degrees;
  final Color color;
  final Color outline;
  final bool northUp;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final center = size.center(Offset.zero);

    if (northUp) {
      final top = center + Offset(0, -(r - 9));
      canvas.drawCircle(top, r * 0.13, Paint()..color = color);
      final text = TextPainter(
        text: TextSpan(
          text: 'N',
          style: TextStyle(
            color: outline,
            fontSize: r * 0.17,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, top - Offset(text.width / 2, text.height / 2));
    }

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(degrees * math.pi / 180);

    final tip = r * 0.8, headLength = r * 0.34, headHalf = r * 0.15;
    final head = Path()
      ..moveTo(0, -tip)
      ..lineTo(headHalf, -tip + headLength)
      ..lineTo(-headHalf, -tip + headLength)
      ..close();
    final shaftWidth = r * 0.07;
    final fill = Paint()..color = color;
    final edge = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 1.2;
    final shaft = Rect.fromLTRB(
      -shaftWidth / 2,
      -tip + headLength - 1,
      shaftWidth / 2,
      r * 0.2,
    );

    if (northUp) {
      final line = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 1.6;
      canvas.drawPath(head, line);
      canvas.drawRect(shaft, line);
    } else {
      canvas.drawRect(shaft, fill);
      canvas.drawPath(head, fill);
      canvas.drawPath(head, edge);
      canvas.drawCircle(Offset.zero, r * 0.09, fill);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(QiblaNeedlePainter old) =>
      degrees != old.degrees ||
      color != old.color ||
      outline != old.outline ||
      northUp != old.northUp;
}

// The rose and ticks are symmetrical decoration. Only a real reading
// can add a needle above the dial.
class CompassDialPainter extends CustomPainter {
  const CompassDialPainter({
    required this.face,
    required this.rim,
    required this.detail,
    required this.glowColor,
    this.glow = 0,
  });

  // 0 = normal gold ring, 1 = fully lit green ring with a soft outer glow.
  final double glow;
  final Color glowColor;

  final Color face;
  final Color rim;
  final Color detail;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final facePaint = Paint()..color = face;
    final fineLine = Paint()
      ..color = detail.withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    if (glow > 0) {
      canvas.drawCircle(
        center,
        radius - 1.75,
        Paint()
          ..color = glowColor.withValues(alpha: 0.55 * glow)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }
    canvas.drawCircle(center, radius - 1, facePaint);
    canvas.drawCircle(
      center,
      radius - 1.75,
      Paint()
        ..color = Color.lerp(rim, glowColor, glow)!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(center, radius - 4.5, fineLine);
    canvas.drawCircle(center, radius - 11, fineLine);

    final tickPaint = Paint()
      ..color = detail.withValues(alpha: 0.7)
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round;
    final tickRadius = radius - 6;
    for (var index = 0; index < 24; index++) {
      final angle = index * math.pi / 12;
      final direction = Offset(math.cos(angle), math.sin(angle));
      final length = index % 6 == 0 ? 4.0 : 2.0;
      canvas.drawLine(
        center + direction * (tickRadius - length),
        center + direction * tickRadius,
        tickPaint,
      );
    }

    // Alternate four long and four short points, with a valley between each.
    final rose = Path();
    for (var index = 0; index < 16; index++) {
      final angle = index * math.pi / 8;
      final distance = switch (index % 4) {
        0 => radius - 12.5,
        2 => radius - 18,
        _ => radius * 0.36,
      };
      final point =
          center + Offset(math.cos(angle), math.sin(angle)) * distance;
      if (index == 0) {
        rose.moveTo(point.dx, point.dy);
      } else {
        rose.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(rose..close(), fineLine);

    // The solid center keeps the small Kaaba or needle clear of the pattern.
    final centerRadius = radius * 0.35;
    canvas.drawCircle(center, centerRadius, facePaint);
    canvas.drawCircle(center, centerRadius, fineLine);
  }

  @override
  bool shouldRepaint(CompassDialPainter oldDelegate) =>
      glow != oldDelegate.glow ||
      glowColor != oldDelegate.glowColor ||
      face != oldDelegate.face ||
      rim != oldDelegate.rim ||
      detail != oldDelegate.detail;
}
