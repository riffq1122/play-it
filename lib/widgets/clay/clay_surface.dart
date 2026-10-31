import 'package:flutter/material.dart';

import '../../theme/clay_colors.dart';
import '../../theme/clay_shadows.dart';
import '../../theme/clay_tokens.dart';
import 'clay_inner_shadow_painter.dart';

class ClaySurface extends StatelessWidget {
  const ClaySurface({
    super.key,
    required this.color,
    required this.child,
    this.gradient,
    this.shadowColor,
    this.radius = ClayRadius.md,
    this.padding = EdgeInsets.zero,
    this.pressed = false,
    this.isCircle = false,
    this.width,
    this.height,
  });

  final Color color;
  final Widget child;
  final Gradient? gradient;
  final Color? shadowColor;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool pressed;
  final bool isCircle;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final elevation = pressed
        ? ClayElevation.pressed(c)
        : ClayElevation.raised(c);
    final borderRadius = isCircle
        ? BorderRadius.zero
        : BorderRadius.circular(radius);

    final List<BoxShadow> outerShadows;
    if (shadowColor != null) {
      if (pressed) {
        outerShadows = [
          BoxShadow(
            color: Color.lerp(shadowColor!, ClayColors.navy, 0.45)!
                .withValues(alpha: 0.28),
            offset: const Offset(0, 3),
            blurRadius: 6,
          ),
        ];
      } else {
        final firmShadow = Color.lerp(shadowColor!, ClayColors.navy, 0.45)!;
        outerShadows = [
          // Firm, well-defined primary card drop shadow
          BoxShadow(
            color: firmShadow.withValues(alpha: 0.30),
            offset: const Offset(0, 6),
            blurRadius: 10,
          ),
          // Soft ambient grounding shadow
          BoxShadow(
            color: firmShadow.withValues(alpha: 0.16),
            offset: const Offset(0, 12),
            blurRadius: 20,
          ),
        ];
      }
    } else if (isCircle) {
      outerShadows = [
        BoxShadow(
          color: c.shadow.withValues(alpha: 0.24),
          offset: const Offset(0, 4),
          blurRadius: 8,
        ),
      ];
    } else {
      outerShadows = elevation.outer;
    }

    return RepaintBoundary(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: gradient == null ? color : null,
          gradient: gradient,
          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isCircle ? null : borderRadius,
          boxShadow: outerShadows,
        ),
        child: CustomPaint(
          painter: ClayInnerShadowPainter(
            shadows: elevation.inner,
            borderRadius: borderRadius,
            isCircle: isCircle,
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
