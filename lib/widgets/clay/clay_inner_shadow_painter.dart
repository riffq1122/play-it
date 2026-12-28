
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ClayInnerShadowPainter extends CustomPainter {
  const ClayInnerShadowPainter({
    required this.shadows,
    required this.borderRadius,
    this.isCircle = false,
  });

  final List<BoxShadow> shadows;
  final BorderRadius borderRadius;
  final bool isCircle;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || shadows.isEmpty) return;

    final rect = Offset.zero & size;
    final rrect = isCircle
        ? RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide / 2))
        : borderRadius.toRRect(rect);

    // Extract top highlight and bottom shade colors from shadows list
    final last = shadows.length > 1 ? shadows.last : shadows.first;
    final shadeColor = last.color;
    final shadeAlpha = shadeColor.a;
    if (shadeAlpha == 0.0) return;

    final shortest = size.shortestSide;

    // 1. Matte 3D bottom-edge depth gradient (no top white lighting/glare)
    final bottomDepthPaint = Paint()
      ..shader = ui.Gradient.linear(
        Alignment.topCenter.withinRect(rect),
        Alignment.bottomCenter.withinRect(rect),
        [
          shadeColor.withValues(alpha: 0.0),
          shadeColor.withValues(alpha: (shadeAlpha * 0.12).clamp(0.0, 1.0)),
          shadeColor.withValues(alpha: (shadeAlpha * 0.35).clamp(0.0, 1.0)),
          shadeColor.withValues(alpha: (shadeAlpha * 0.68).clamp(0.0, 1.0)),
        ],
        const [0.76, 0.86, 0.94, 1.0],
      );
    canvas.drawRRect(rrect, bottomDepthPaint);

    // 2. Defined 3D bottom lip rim (gives the thick matte clay slab look from reference)
    final rimWidth = (shortest * 0.032).clamp(1.5, 2.5);
    final rimRRect = rrect.deflate(rimWidth * 0.5);
    if (rimRRect.width > 0 && rimRRect.height > 0) {
      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rimWidth
        ..shader = ui.Gradient.linear(
          Alignment.topCenter.withinRect(rect),
          Alignment.bottomCenter.withinRect(rect),
          [
            shadeColor.withValues(alpha: 0.0),
            shadeColor.withValues(alpha: (shadeAlpha * 0.25).clamp(0.0, 1.0)),
            shadeColor.withValues(alpha: (shadeAlpha * 0.85).clamp(0.0, 1.0)),
          ],
          const [0.55, 0.80, 1.0],
        );
      canvas.drawRRect(rimRRect, rimPaint);
    }
  }

  @override
  bool shouldRepaint(covariant ClayInnerShadowPainter oldDelegate) {
    return oldDelegate.isCircle != isCircle ||
        oldDelegate.borderRadius != borderRadius ||
        !listEquals(oldDelegate.shadows, shadows);
  }
}
