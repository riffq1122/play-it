import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/clay_colors.dart';
import '../models/ludo_models.dart';
import 'ludo_color_theme.dart';

/// Komponen bidak Ludo bergaya **Map Pin 3D Clay** yang dirender via
/// [CustomPaint] di dalam [RepaintBoundary] agar tekstur pin di-cache GPU
/// selama animasi pergerakan bidak.
class LudoTokenPiece extends StatelessWidget {
  const LudoTokenPiece({
    super.key,
    required this.color,
    required this.size,
    this.isSelectable = false,
    this.isBlockade = false,
    this.isHighlighted = false,
    this.isOnSafeSquare = false,
  });

  final LudoColor color;
  final double size;
  final bool isSelectable;
  final bool isBlockade;
  final bool isHighlighted;
  final bool isOnSafeSquare;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.square(size),
          isComplex: false,
          willChange: false,
          painter: _LudoPinPainter(
            color: color,
            isSelectable: isSelectable,
            isBlockade: isBlockade,
            isHighlighted: isHighlighted,
            isOnSafeSquare: isOnSafeSquare,
          ),
        ),
      ),
    );
  }
}

class _LudoPinPainter extends CustomPainter {
  const _LudoPinPainter({
    required this.color,
    required this.isSelectable,
    required this.isBlockade,
    required this.isHighlighted,
    required this.isOnSafeSquare,
  });

  final LudoColor color;
  final bool isSelectable;
  final bool isBlockade;
  final bool isHighlighted;
  final bool isOnSafeSquare;

  static const Color _boneWhite = Color(0xFFF9F6EE);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;

    final base = color.primaryColor;
    final isActive =
        isSelectable || (!isOnSafeSquare && (isHighlighted || isBlockade));

    // 1. Soft elliptical ground shadow near bottom tip (GPU-friendly gradient, no blur pass)
    final shadowRect = Rect.fromCenter(
      center: Offset(w * 0.5, h * 0.91),
      width: w * 0.48,
      height: h * 0.11,
    );
    final shadowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          ClayColors.navy.withValues(alpha: isActive ? 0.34 : 0.24),
          ClayColors.navy.withValues(alpha: 0.0),
        ],
        stops: const [0.35, 1.0],
      ).createShader(shadowRect);
    canvas.drawOval(shadowRect, shadowPaint);

    // 2. Classic Map Pin teardrop Path
    final headCenter = Offset(w * 0.5, h * 0.38);
    final headRadius = w * 0.34;
    final tipPoint = Offset(w * 0.5, h * 0.90);

    // Angle below horizontal where the circular head transitions smoothly
    // into the tapering cubic Bezier sides.
    const joinAngle = 0.35;
    final cosA = math.cos(joinAngle);
    final sinA = math.sin(joinAngle);
    final rightJoin = Offset(
      headCenter.dx + headRadius * cosA,
      headCenter.dy + headRadius * sinA,
    );
    final leftJoin = Offset(
      headCenter.dx - headRadius * cosA,
      headCenter.dy + headRadius * sinA,
    );

    final tangentLen = w * 0.16;
    final tipHandleDx = w * 0.035;

    final pinPath = Path()
      ..arcTo(
        Rect.fromCircle(center: headCenter, radius: headRadius),
        math.pi - joinAngle,
        math.pi + 2 * joinAngle,
        true,
      )
      ..cubicTo(
        rightJoin.dx - sinA * tangentLen,
        rightJoin.dy + cosA * tangentLen,
        tipPoint.dx + tipHandleDx,
        tipPoint.dy,
        tipPoint.dx,
        tipPoint.dy,
      )
      ..cubicTo(
        tipPoint.dx - tipHandleDx,
        tipPoint.dy,
        leftJoin.dx + sinA * tangentLen,
        leftJoin.dy + cosA * tangentLen,
        leftJoin.dx,
        leftJoin.dy,
      )
      ..close();

    // 3. High-contrast outer highlight halo/glow (layered strokes, no offscreen MaskFilter.blur)
    if (isActive) {
      final outerGlowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = (w * 0.26).clamp(5.0, 9.6)
        ..color = ClayColors.primary.withValues(alpha: 0.28);
      canvas.drawPath(pinPath, outerGlowPaint);

      final innerGlowPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = (w * 0.20).clamp(4.0, 7.6)
        ..color = ClayColors.primary.withValues(alpha: 0.52);
      canvas.drawPath(pinPath, innerGlowPaint);

      final haloRingPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = (w * 0.14).clamp(3.6, 5.8)
        ..color = ClayColors.white.withValues(alpha: 0.96);
      canvas.drawPath(pinPath, haloRingPaint);
    }

    // 4. 3D clay gradient body fill
    final topLight = Color.lerp(base, ClayColors.white, 0.38)!;
    final bottomShade = Color.lerp(base, ClayColors.navy, 0.36)!;
    final bodyShader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [topLight, base, bottomShade],
      stops: const [0.0, 0.52, 1.0],
    ).createShader(pinPath.getBounds());

    final bodyPaint = Paint()
      ..style = PaintingStyle.fill
      ..shader = bodyShader;
    canvas.drawPath(pinPath, bodyPaint);

    // 5. Crisp outer border
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = isActive ? 2.0 : 1.4
      ..color = isActive ? ClayColors.navy : ClayColors.white;
    canvas.drawPath(pinPath, borderPaint);

    // 6. Signature circular map-pin center hole + inner rim
    final holeRadius = w * 0.135;
    final holeFillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = _boneWhite;
    canvas.drawCircle(headCenter, holeRadius, holeFillPaint);

    final holeRimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.045).clamp(1.0, 2.0)
      ..color = Color.lerp(base, ClayColors.navy, 0.28)!;
    canvas.drawCircle(headCenter, holeRadius, holeRimPaint);

    // 7. Small top-left specular highlight dot on the pin head
    final specularCenter = Offset(
      headCenter.dx - w * 0.165,
      headCenter.dy - h * 0.165,
    );
    final specularPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = ClayColors.white.withValues(alpha: 0.72);
    canvas.drawCircle(specularCenter, w * 0.048, specularPaint);
  }

  @override
  bool shouldRepaint(covariant _LudoPinPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.isSelectable != isSelectable ||
        oldDelegate.isBlockade != isBlockade ||
        oldDelegate.isHighlighted != isHighlighted ||
        oldDelegate.isOnSafeSquare != isOnSafeSquare;
  }
}

