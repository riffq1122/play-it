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

  static final Map<int, List<BoxShadow>> _raisedShadowCache = {};
  static final Map<int, List<BoxShadow>> _pressedShadowCache = {};
  static final Map<int, List<BoxShadow>> _circleShadowCache = {};

  static List<BoxShadow> _coloredShadows(Color shadowColor, bool pressed) {
    final key = shadowColor.toARGB32();
    if (pressed) {
      return _pressedShadowCache.putIfAbsent(
        key,
        () => [
          BoxShadow(
            color: Color.lerp(shadowColor, ClayColors.navy, 0.45)!
                .withValues(alpha: 0.28),
            offset: const Offset(0, 3),
            blurRadius: 6,
          ),
        ],
      );
    }
    return _raisedShadowCache.putIfAbsent(key, () {
      final firmShadow = Color.lerp(shadowColor, ClayColors.navy, 0.45)!;
      return [
        BoxShadow(
          color: firmShadow.withValues(alpha: 0.30),
          offset: const Offset(0, 6),
          blurRadius: 9,
        ),
        BoxShadow(
          color: firmShadow.withValues(alpha: 0.16),
          offset: const Offset(0, 10),
          blurRadius: 14,
        ),
      ];
    });
  }

  static List<BoxShadow> _circleShadows(Color shadowColor) {
    return _circleShadowCache.putIfAbsent(
      shadowColor.toARGB32(),
      () => [
        BoxShadow(
          color: shadowColor.withValues(alpha: 0.24),
          offset: const Offset(0, 4),
          blurRadius: 7,
        ),
      ],
    );
  }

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
      outerShadows = _coloredShadows(shadowColor!, pressed);
    } else if (isCircle) {
      outerShadows = _circleShadows(c.shadow);
    } else {
      outerShadows = elevation.outer;
    }

    return Container(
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
    );
  }
}
