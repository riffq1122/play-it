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
    final first = shadows.first;
    final last = shadows.length > 1 ? shadows.last : first;

    // Determine whether highlight is at top (raised) or bottom (pressed)
    final isPressed = first.offset.dy < 0;
    final topColor = isPressed ? last.color : first.color;
    final bottomColor = isPressed ? first.color : last.color;

    final shortest = size.shortestSide;
    final bevelDepth = (shortest * 0.22).clamp(4.0, 14.0);
    final topStop = (bevelDepth / size.height).clamp(0.08, 0.35);
    final bottomStop = (1.0 - (bevelDepth / size.height)).clamp(0.65, 0.92);

    // 1. Fast single-pass inner surface bevel gradient (no clip, no blur)
    final fillPaint = Paint()
      ..shader = ui.Gradient.linear(
        rect.topCenter,
        rect.bottomCenter,
        [
          topColor.withValues(alpha: topColor.a * 0.65),
          topColor.withValues(alpha: 0.0),
          bottomColor.withValues(alpha: 0.0),
          bottomColor.withValues(alpha: bottomColor.a * 0.65),
        ],
        [0.0, topStop, bottomStop, 1.0],
      );
    canvas.drawRRect(rrect, fillPaint);

    // 2. Crisp 3D clay inner rim highlight & shade stroke
    final strokeWidth = (shortest * 0.06).clamp(1.5, 3.0);
    final rimRRect = rrect.deflate(strokeWidth * 0.5);
    if (rimRRect.width > 0 && rimRRect.height > 0) {
      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          [
            topColor,
            topColor.withValues(alpha: 0.0),
            bottomColor.withValues(alpha: 0.0),
            bottomColor,
          ],
          [0.0, 0.28, 0.72, 1.0],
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
