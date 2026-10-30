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
    this.radius = ClayRadius.md,
    this.padding = EdgeInsets.zero,
    this.pressed = false,
    this.isCircle = false,
    this.width,
    this.height,
  });

  final Color color;
  final Widget child;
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
    final innerRadius = isCircle
        ? BorderRadius.zero
        : BorderRadius.circular(
            (radius - ClaySize.border).clamp(0.0, double.infinity),
          );

    return RepaintBoundary(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: isCircle ? null : borderRadius,
          border: Border.all(color: c.border, width: ClaySize.border),
          boxShadow: [elevation.outer],
        ),
        child: CustomPaint(
          painter: ClayInnerShadowPainter(
            shadows: elevation.inner,
            borderRadius: innerRadius,
            isCircle: isCircle,
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
