import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

enum GameIllustrationType {
  ludo,
  barricade,
  catPaws,
  impostor,
}

class GameCardIllustration extends StatelessWidget {
  const GameCardIllustration({
    super.key,
    required this.type,
  });

  final GameIllustrationType type;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GameCardIllustrationPainter(type: type),
      size: Size.infinite,
    );
  }
}

class _GameCardIllustrationPainter extends CustomPainter {
  const _GameCardIllustrationPainter({required this.type});

  final GameIllustrationType type;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    switch (type) {
      case GameIllustrationType.ludo:
        _paintLudo(canvas, size);
      case GameIllustrationType.barricade:
        _paintBarricade(canvas, size);
      case GameIllustrationType.catPaws:
        _paintCatPaws(canvas, size);
      case GameIllustrationType.impostor:
        _paintImpostor(canvas, size);
    }
  }

  void _paintLudo(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final s = math.min(w, h);

    // 3rd layer (back-most fanned translucent die)
    _drawDie(
      canvas: canvas,
      center: Offset(w * 0.55, h * 0.43),
      dieSize: s * 0.43,
      rotation: 0.48,
      fillColor: Colors.white.withValues(alpha: 0.24),
      pipColor: const Color(0xFFF2C299).withValues(alpha: 0.48),
      pips: const [
        Offset(0.24, -0.24),
        Offset(0.24, 0.24),
      ],
    );

    // 2nd layer (middle fanned translucent die)
    _drawDie(
      canvas: canvas,
      center: Offset(w * 0.43, h * 0.37),
      dieSize: s * 0.45,
      rotation: 0.19,
      fillColor: Colors.white.withValues(alpha: 0.42),
      pipColor: const Color(0xFFEFBD92).withValues(alpha: 0.58),
      pips: const [
        Offset(0.24, -0.24),
        Offset(0.0, 0.0),
        Offset(0.24, 0.24),
      ],
    );

    // 1st layer (foreground soft white 5-pip die, no black outline)
    final frontCenter = Offset(w * 0.29, h * 0.29);
    final frontSize = s * 0.46;
    const frontRotation = -0.17;

    canvas.save();
    canvas.translate(frontCenter.dx, frontCenter.dy);
    canvas.rotate(frontRotation);

    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: frontSize,
      height: frontSize,
    );
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(frontSize * 0.20),
    );

    // Soft warm shadow separating front die from middle translucent die
    final shadowPaint = Paint()
      ..color = const Color(0xFFE09254).withValues(alpha: 0.20)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7.0);
    canvas.drawRRect(rrect.shift(Offset(frontSize * 0.03, frontSize * 0.05)), shadowPaint);

    // Crisp matte white body
    final bodyPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.95);
    canvas.drawRRect(rrect, bodyPaint);

    // 5 recessed clay-dimple pips (quincunx)
    const frontPips = [
      Offset(-0.24, -0.24),
      Offset(0.24, -0.24),
      Offset(0.0, 0.0),
      Offset(-0.24, 0.24),
      Offset(0.24, 0.24),
    ];
    final pipRadius = frontSize * 0.082;
    for (final p in frontPips) {
      final pipCenter = Offset(p.dx * frontSize, p.dy * frontSize);
      final pipRect = Rect.fromCircle(center: pipCenter, radius: pipRadius);
      final pipPaint = Paint()
        ..shader = ui.Gradient.linear(
          pipRect.topLeft,
          pipRect.bottomRight,
          [
            const Color(0xFFE5B892).withValues(alpha: 0.85),
            const Color(0xFFF9E9DC).withValues(alpha: 0.90),
          ],
        );
      canvas.drawCircle(pipCenter, pipRadius, pipPaint);
    }

    canvas.restore();
  }

  void _drawDie({
    required Canvas canvas,
    required Offset center,
    required double dieSize,
    required double rotation,
    required Color fillColor,
    required Color pipColor,
    required List<Offset> pips,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    final rect = Rect.fromCenter(
      center: Offset.zero,
      width: dieSize,
      height: dieSize,
    );
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(dieSize * 0.20),
    );
    canvas.drawRRect(rrect, Paint()..color = fillColor);

    final pipPaint = Paint()..color = pipColor;
    final pipRadius = dieSize * 0.076;
    for (final p in pips) {
      canvas.drawCircle(
        Offset(p.dx * dieSize, p.dy * dieSize),
        pipRadius,
        pipPaint,
      );
    }

    canvas.restore();
  }

  void _paintBarricade(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final s = math.min(w, h);

    final center = Offset(w * 0.50, h * 0.385);
    final shieldW = s * 0.55;
    final shieldH = s * 0.61;

    // Soft outer feather glow
    final outerGlowPath = _buildShieldPath(
      center: center,
      width: shieldW * 1.15,
      height: shieldH * 1.13,
    );
    canvas.drawPath(
      outerGlowPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.24)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
    );

    // Translucent pastel halo rim
    final haloPath = _buildShieldPath(
      center: center,
      width: shieldW * 1.10,
      height: shieldH * 1.08,
    );
    canvas.drawPath(
      haloPath,
      Paint()..color = Colors.white.withValues(alpha: 0.38),
    );

    // Main soft white shield
    final mainPath = _buildShieldPath(
      center: center,
      width: shieldW,
      height: shieldH,
    );
    canvas.drawPath(
      mainPath,
      Paint()..color = Colors.white.withValues(alpha: 0.95),
    );
  }

  Path _buildShieldPath({
    required Offset center,
    required double width,
    required double height,
  }) {
    final cx = center.dx;
    final top = center.dy - height * 0.5;
    final bottom = center.dy + height * 0.5;
    final hw = width * 0.5;
    final shoulderY = top + height * 0.16;

    return Path()
      // Start slightly right of the rounded top crest peak
      ..moveTo(cx, top)
      // Upper-right crest slope to right shoulder
      ..cubicTo(
        cx + hw * 0.32,
        top + height * 0.045,
        cx + hw * 0.72,
        shoulderY - height * 0.025,
        cx + hw * 0.93,
        shoulderY - height * 0.006,
      )
      // Rounded right shoulder corner
      ..quadraticBezierTo(
        cx + hw,
        shoulderY,
        cx + hw,
        shoulderY + height * 0.065,
      )
      // Right side curving gracefully to bottom tip
      ..cubicTo(
        cx + hw * 0.98,
        top + height * 0.55,
        cx + hw * 0.50,
        top + height * 0.84,
        cx + hw * 0.06,
        bottom - height * 0.015,
      )
      // Smooth rounded bottom point
      ..quadraticBezierTo(
        cx,
        bottom + height * 0.006,
        cx - hw * 0.06,
        bottom - height * 0.015,
      )
      // Left side mirroring up to left shoulder
      ..cubicTo(
        cx - hw * 0.50,
        top + height * 0.84,
        cx - hw * 0.98,
        top + height * 0.55,
        cx - hw,
        shoulderY + height * 0.065,
      )
      // Rounded left shoulder corner
      ..quadraticBezierTo(
        cx - hw,
        shoulderY,
        cx - hw * 0.93,
        shoulderY - height * 0.006,
      )
      // Upper-left crest slope back to top peak
      ..cubicTo(
        cx - hw * 0.72,
        shoulderY - height * 0.025,
        cx - hw * 0.32,
        top + height * 0.045,
        cx,
        top,
      )
      ..close();
  }

  void _paintCatPaws(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final s = math.min(w, h);

    // 1. Background translucent fish silhouette (facing left)
    final fy = h * 0.43;
    final fishBody = Path()
      ..moveTo(w * 0.055, fy)
      ..cubicTo(
        w * 0.16,
        fy - s * 0.155,
        w * 0.56,
        fy - s * 0.155,
        w * 0.775,
        fy - s * 0.028,
      )
      // Upper tail fin
      ..lineTo(w * 0.925, fy - s * 0.125)
      ..quadraticBezierTo(
        w * 0.895,
        fy,
        w * 0.925,
        fy + s * 0.125,
      )
      // Lower tail peduncle & belly back to nose
      ..lineTo(w * 0.775, fy + s * 0.028)
      ..cubicTo(
        w * 0.56,
        fy + s * 0.155,
        w * 0.16,
        fy + s * 0.155,
        w * 0.055,
        fy,
      )
      ..close();

    // Gill crescent cutout
    final gillCutout = Path()
      ..moveTo(w * 0.215, fy - s * 0.095)
      ..quadraticBezierTo(w * 0.252, fy, w * 0.215, fy + s * 0.095)
      ..lineTo(w * 0.198, fy + s * 0.088)
      ..quadraticBezierTo(w * 0.233, fy, w * 0.198, fy - s * 0.088)
      ..close();

    // Tiny 'x' eye cutout on the fish head
    final eyeCenter = Offset(w * 0.135, fy - s * 0.012);
    final eyeCutout = Path.combine(
      PathOperation.union,
      _rotatedBarPath(eyeCenter, s * 0.040, s * 0.011, math.pi / 4),
      _rotatedBarPath(eyeCenter, s * 0.040, s * 0.011, -math.pi / 4),
    );

    final cutouts = Path.combine(PathOperation.union, gillCutout, eyeCutout);
    final fishFinal = Path.combine(PathOperation.difference, fishBody, cutouts);

    canvas.drawPath(
      fishFinal,
      Paint()..color = Colors.white.withValues(alpha: 0.36),
    );

    // 2. Foreground soft white cat paw print
    final px = w * 0.51;
    final py = h * 0.42;
    final pawPaint = Paint()..color = Colors.white.withValues(alpha: 0.74);

    // Main 3-lobed palm pad
    final palmPath = _buildCatPalmPath(
      center: Offset(px, py + s * 0.105),
      width: s * 0.40,
      height: s * 0.285,
    );
    canvas.drawPath(palmPath, pawPaint);

    // 4 oval toe beans arched above palm pad
    final toes = <({Offset offset, double rx, double ry, double angle})>[
      (
        offset: Offset(px - s * 0.225, py - s * 0.015),
        rx: s * 0.062,
        ry: s * 0.088,
        angle: -0.40,
      ),
      (
        offset: Offset(px - s * 0.082, py - s * 0.142),
        rx: s * 0.065,
        ry: s * 0.095,
        angle: -0.14,
      ),
      (
        offset: Offset(px + s * 0.082, py - s * 0.142),
        rx: s * 0.065,
        ry: s * 0.095,
        angle: 0.14,
      ),
      (
        offset: Offset(px + s * 0.225, py - s * 0.015),
        rx: s * 0.062,
        ry: s * 0.088,
        angle: 0.40,
      ),
    ];

    for (final toe in toes) {
      canvas.save();
      canvas.translate(toe.offset.dx, toe.offset.dy);
      canvas.rotate(toe.angle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: toe.rx * 2,
          height: toe.ry * 2,
        ),
        pawPaint,
      );
      canvas.restore();
    }
  }

  Path _rotatedBarPath(
    Offset center,
    double length,
    double thickness,
    double angle,
  ) {
    final hl = length * 0.5;
    final ht = thickness * 0.5;
    final cosA = math.cos(angle);
    final sinA = math.sin(angle);

    Offset rot(double x, double y) => Offset(
      center.dx + x * cosA - y * sinA,
      center.dy + x * sinA + y * cosA,
    );

    return Path()
      ..moveTo(rot(-hl, -ht).dx, rot(-hl, -ht).dy)
      ..lineTo(rot(hl, -ht).dx, rot(hl, -ht).dy)
      ..lineTo(rot(hl, ht).dx, rot(hl, ht).dy)
      ..lineTo(rot(-hl, ht).dx, rot(-hl, ht).dy)
      ..close();
  }

  Path _buildCatPalmPath({
    required Offset center,
    required double width,
    required double height,
  }) {
    final cx = center.dx;
    final cy = center.dy;
    final hw = width * 0.5;
    final hh = height * 0.5;

    return Path()
      ..moveTo(cx, cy - hh)
      ..cubicTo(
        cx + hw * 0.48,
        cy - hh,
        cx + hw,
        cy - hh * 0.22,
        cx + hw,
        cy + hh * 0.28,
      )
      ..cubicTo(
        cx + hw,
        cy + hh * 0.88,
        cx + hw * 0.46,
        cy + hh * 1.08,
        cx,
        cy + hh * 0.80,
      )
      ..cubicTo(
        cx - hw * 0.46,
        cy + hh * 1.08,
        cx - hw,
        cy + hh * 0.88,
        cx - hw,
        cy + hh * 0.28,
      )
      ..cubicTo(
        cx - hw,
        cy - hh * 0.22,
        cx - hw * 0.48,
        cy - hh,
        cx,
        cy - hh,
      )
      ..close();
  }

  void _paintImpostor(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final s = math.min(w, h);

    final crewPaint = Paint()..color = Colors.white.withValues(alpha: 0.68);

    // Left background crewmate silhouette
    final leftCrew = _buildPersonBustPath(
      headCenter: Offset(w * 0.37, h * 0.25),
      headRadius: s * 0.088,
      bodyWidth: s * 0.26,
      bodyHeight: s * 0.20,
    );
    canvas.drawPath(leftCrew, crewPaint);

    // Right background crewmate silhouette
    final rightCrew = _buildPersonBustPath(
      headCenter: Offset(w * 0.71, h * 0.25),
      headRadius: s * 0.088,
      bodyWidth: s * 0.26,
      bodyHeight: s * 0.20,
    );
    canvas.drawPath(rightCrew, crewPaint);

    // Center foreground Impostor silhouette (soft matte coral-red)
    final impostorHead = Offset(w * 0.54, h * 0.34);
    final impostorHeadR = s * 0.096;
    final impostorBodyH = s * 0.225;
    final impostorPath = _buildPersonBustPath(
      headCenter: impostorHead,
      headRadius: impostorHeadR,
      bodyWidth: s * 0.29,
      bodyHeight: impostorBodyH,
    );

    // Subtle soft sky-tinted shadow behind the red Impostor figure
    canvas.drawPath(
      impostorPath.shift(Offset(0, s * 0.018)),
      Paint()
        ..color = const Color(0xFF4A8FE7).withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.5),
    );

    final topY = impostorHead.dy - impostorHeadR;
    final bottomY = impostorHead.dy + impostorHeadR * 1.18 + impostorBodyH;
    final impostorPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(w * 0.54, topY),
        Offset(w * 0.54, bottomY),
        const [
          Color(0xFFE7787C),
          Color(0xFFDC6468),
        ],
      );
    canvas.drawPath(impostorPath, impostorPaint);
  }

  Path _buildPersonBustPath({
    required Offset headCenter,
    required double headRadius,
    required double bodyWidth,
    required double bodyHeight,
  }) {
    final cx = headCenter.dx;
    final headPath = Path()
      ..addOval(Rect.fromCircle(center: headCenter, radius: headRadius));

    final bodyTop = headCenter.dy + headRadius * 1.16;
    final bodyBottom = bodyTop + bodyHeight;
    final hw = bodyWidth * 0.5;
    final cornerR = bodyWidth * 0.22;

    final bodyPath = Path()
      ..moveTo(cx, bodyTop)
      ..cubicTo(
        cx + hw * 0.65,
        bodyTop,
        cx + hw,
        bodyTop + bodyHeight * 0.38,
        cx + hw,
        bodyBottom - cornerR,
      )
      ..quadraticBezierTo(
        cx + hw,
        bodyBottom,
        cx + hw - cornerR,
        bodyBottom,
      )
      ..lineTo(cx - hw + cornerR, bodyBottom)
      ..quadraticBezierTo(
        cx - hw,
        bodyBottom,
        cx - hw,
        bodyBottom - cornerR,
      )
      ..cubicTo(
        cx - hw,
        bodyTop + bodyHeight * 0.38,
        cx - hw * 0.65,
        bodyTop,
        cx,
        bodyTop,
      )
      ..close();

    return Path.combine(PathOperation.union, headPath, bodyPath);
  }

  @override
  bool shouldRepaint(covariant _GameCardIllustrationPainter oldDelegate) {
    return oldDelegate.type != type;
  }
}
