import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Six independently animated lily tepals, hand drawn in local vector paths.
class SplashLily extends StatelessWidget {
  const SplashLily({super.key, required this.progress});
  final double progress;

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? constraints.maxWidth.clamp(280.0, 360.0).toDouble()
            : 360.0;
        return CustomPaint(
          painter: _LilyPainter(progress.clamp(0.0, 1.0).toDouble()),
          child: SizedBox(width: width, height: width * 1.08),
        );
      });
}

class _LilyPainter extends CustomPainter {
  const _LilyPainter(this.progress);
  final double progress;

  static const _petals = <_PetalSpec>[
    _PetalSpec(-2.12, .51, .205, false),
    _PetalSpec(-1.00, .56, .22, true),
    _PetalSpec(.08, .52, .19, false),
    _PetalSpec(1.04, .50, .20, true),
    _PetalSpec(2.10, .54, .20, false),
    _PetalSpec(3.12, .48, .185, true),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final base = Offset(size.width * .50, size.height * .57);
    final stemT =
        Curves.easeOutCubic.transform((progress / .20).clamp(0.0, 1.0));

    // Long, lightly curved stem and two understated leaves.
    final stemPath = Path()
      ..moveTo(base.dx, base.dy + s * .045)
      ..quadraticBezierTo(base.dx - s * .045, base.dy + s * .47,
          base.dx + s * .035, size.height * .97);
    canvas.drawPath(
        stemPath,
        Paint()
          ..color = const Color(0xFF687B4D).withValues(alpha: stemT)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * .009
          ..strokeCap = StrokeCap.round);
    _drawLeaf(canvas, Offset(base.dx + s * .02, base.dy + s * .25), s,
        direction: -1, reveal: stemT * .92);
    _drawLeaf(canvas, Offset(base.dx - s * .005, base.dy + s * .37), s,
        direction: 1, reveal: stemT * .78);

    // Outer tepals open first, then the inner trio. Their axes, lengths and
    // widths vary slightly to keep the open flower natural rather than radial.
    for (final petal in _petals) {
      final start = petal.inner ? .15 : .0;
      final end = petal.inner ? .85 : .74;
      final local = ((progress - start) / (end - start)).clamp(0.0, 1.0);
      final open = Curves.easeInOutCubic.transform(local.toDouble());
      _drawPetal(canvas, base, s, petal, open, progress);
    }

    // Filaments emerge only after the inner tepals have opened.
    final stamenProgress = Curves.easeOutCubic
        .transform(((progress - .76) / .22).clamp(0.0, 1.0).toDouble());
    if (stamenProgress > 0) _drawStamens(canvas, base, s, stamenProgress);

    final settle = Curves.easeOutCubic
        .transform(((progress - .90) / .10).clamp(0.0, 1.0).toDouble());
    if (settle > 0) _drawSparkles(canvas, base, s, 1 - settle);
  }

  void _drawPetal(Canvas canvas, Offset base, double s, _PetalSpec spec,
      double open, double animationProgress) {
    final ease = open.clamp(0.0, 1.0).toDouble();
    final settleT =
        ((animationProgress - .88) / .12).clamp(0.0, 1.0).toDouble();
    final settleAngle = math.sin((animationProgress - .88) * math.pi * 2) *
        .022 *
        (1 - settleT);
    final angle = spec.angle * ease + settleAngle;
    final length = s * spec.length;
    final width = s * spec.width;
    final petalScale = 0.35 + 0.65 * Curves.easeOutCubic.transform(open.clamp(0.0, 1.0));
    final petalAlpha = (0.35 + 0.65 * open).clamp(0.0, 1.0);

    canvas.save();
    canvas.translate(base.dx, base.dy);
    canvas.rotate(-math.pi / 2 + angle);
    canvas.scale(
      (.18 + ease * .82) * petalScale,
      (.45 + ease * .55) * petalScale,
    );

    // Broad, tapering tepals with a small recurved split at the tip.
    final path = Path()
      ..moveTo(0, s * .035)
      ..cubicTo(-width * .72, -length * .19, -width * .76, -length * .67,
          -width * .30, -length * .94)
      ..cubicTo(-width * .17, -length * 1.005, -width * .07, -length * .96, 0,
          -length * .90)
      ..cubicTo(width * .07, -length * .96, width * .17, -length * 1.005,
          width * .30, -length * .94)
      ..cubicTo(
          width * .76, -length * .67, width * .72, -length * .19, 0, s * .035)
      ..close();
    final rect = Rect.fromCenter(
        center: Offset(0, -length * .46), width: width * 1.7, height: length);
    final colors = (spec.inner
        ? const [Color(0xFFFFC5D9), Color(0xFFEF719E), Color(0xFFD84C86)]
        : const [Color(0xFFFFE0E9), Color(0xFFF68BAE), Color(0xFFD6548A)])
        .map((c) => c.withValues(alpha: c.a * petalAlpha))
        .toList();

    canvas.drawShadow(
        path,
        const Color(0xFF8F315D).withValues(alpha: 0.35 * petalAlpha),
        s * .035,
        true);
    canvas.drawPath(
        path,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: colors,
            stops: const [0, .58, 1],
          ).createShader(rect));

    // A central pink vein, fine edge highlight and brush-like magenta marks.
    final vein = Paint()
      ..color = const Color(0xFFB73570).withValues(alpha: .52 * ease * petalAlpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * .006
      ..strokeCap = StrokeCap.round;
    final veinPath = Path()
      ..moveTo(0, -s * .015)
      ..cubicTo(
          -s * .008, -length * .30, s * .012, -length * .60, 0, -length * .89);
    canvas.drawPath(veinPath, vein);
    final highlight = Paint()
      ..color = const Color(0xFFFFF5F7).withValues(alpha: .72 * ease * petalAlpha)
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * .008
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
        Path()
          ..moveTo(-width * .12, -length * .18)
          ..quadraticBezierTo(
              -width * .35, -length * .53, -width * .18, -length * .78),
        highlight);

    final marks = Paint()
      ..color = const Color(0xFFA92561).withValues(alpha: .76 * ease * petalAlpha)
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final y = length * (.18 + (i % 4) * .065);
      final side = i.isEven ? -1.0 : 1.0;
      final x = side * width * (.13 + (i % 3) * .105);
      canvas.drawOval(
          Rect.fromCenter(
              center: Offset(x, -y),
              width: s * (i % 3 == 0 ? .018 : .011),
              height: s * .032),
          marks);
      if (i < 3) {
        canvas.drawLine(
            Offset(0, -y + s * .01),
            Offset(x, -y - s * .02),
            Paint()
              ..color = const Color(0xFFBA3A73).withValues(alpha: .46 * ease * petalAlpha)
              ..strokeWidth = s * .005);
      }
    }
    canvas.restore();
  }

  void _drawStamens(Canvas canvas, Offset base, double s, double reveal) {
    final specs = <(double, double, double)>[
      (-.40, .32, .80),
      (-.27, .40, .93),
      (-.12, .35, 1.0),
      (.12, .39, .96),
      (.27, .34, .88),
      (.40, .30, .78),
    ];
    for (final spec in specs) {
      final dx = spec.$1 * s * reveal;
      final rise = spec.$2 * s * reveal;
      final end = base + Offset(dx, -rise);
      final path = Path()
        ..moveTo(base.dx, base.dy - s * .015)
        ..cubicTo(base.dx + dx * .2, base.dy - rise * .15, base.dx + dx * .78,
            end.dy + rise * .18, end.dx, end.dy);
      canvas.drawPath(
          path,
          Paint()
            ..color = const Color(0xFF6E7C43)
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * .008
            ..strokeCap = StrokeCap.round);
      canvas.save();
      canvas.translate(end.dx, end.dy);
      canvas.rotate(spec.$1 * .18);
      final anther = RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset.zero, width: s * .025, height: s * .10),
          Radius.circular(s * .014));
      canvas.drawRRect(anther, Paint()..color = const Color(0xFF8A512B));
      canvas.drawRRect(
          anther,
          Paint()
            ..color = const Color(0xFFD5A35C)
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * .004);
      canvas.restore();
    }
  }

  void _drawLeaf(Canvas canvas, Offset start, double s,
      {required double direction, required double reveal}) {
    if (reveal <= 0) return;
    canvas.save();
    canvas.translate(start.dx, start.dy);
    canvas.rotate(direction * -.58);
    canvas.scale(reveal, reveal);
    final leaf = Path()
      ..moveTo(0, 0)
      ..cubicTo(direction * s * .10, -s * .15, direction * s * .27, -s * .16,
          direction * s * .31, -s * .04)
      ..cubicTo(
          direction * s * .23, s * .06, direction * s * .10, s * .065, 0, 0)
      ..close();
    canvas.drawPath(
        leaf,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFB4C18B), Color(0xFF71834E)],
          ).createShader(Rect.fromLTWH(-s * .2, -s * .18, s * .55, s * .3)));
    canvas.drawPath(
        leaf,
        Paint()
          ..color = const Color(0xFF5E7042)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * .005);
    canvas.drawLine(
        Offset.zero,
        Offset(direction * s * .27, -s * .045),
        Paint()
          ..color = const Color(0xFF596B3D)
          ..strokeWidth = s * .004);
    canvas.restore();
  }

  void _drawSparkles(Canvas canvas, Offset base, double s, double opacity) {
    if (opacity <= 0) return;
    const points = [Offset(-.40, -.35), Offset(.43, -.32), Offset(.02, -.52)];
    for (final point in points) {
      final p = base + Offset(point.dx * s, point.dy * s);
      final paint = Paint()
        ..color = Colors.white.withValues(alpha: .70 * opacity);
      canvas.drawCircle(p, s * .012, paint);
      canvas.drawLine(Offset(p.dx - s * .025, p.dy),
          Offset(p.dx + s * .025, p.dy), paint..strokeWidth = s * .005);
      canvas.drawLine(Offset(p.dx, p.dy - s * .025),
          Offset(p.dx, p.dy + s * .025), paint..strokeWidth = s * .005);
    }
  }

  @override
  bool shouldRepaint(covariant _LilyPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _PetalSpec {
  const _PetalSpec(this.angle, this.length, this.width, this.inner);
  final double angle;
  final double length;
  final double width;
  final bool inner;
}

