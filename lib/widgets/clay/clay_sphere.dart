import 'package:flutter/material.dart';

import '../../theme/clay_colors.dart';
import 'clay_surface.dart';

class ClaySphere extends StatelessWidget {
  const ClaySphere({
    super.key,
    required this.diameter,
    required this.color,
    this.icon,
    this.iconColor,
    this.iconSize,
    this.pressed = false,
    this.hasHaloRing = false,
  });

  final double diameter;
  final Color color;
  final IconData? icon;
  final Color? iconColor;
  final double? iconSize;
  final bool pressed;
  final bool hasHaloRing;

  @override
  Widget build(BuildContext context) {
    final effectiveIconColor =
        iconColor ??
        ((color == ClayColors.primary ||
                color == ClayColors.sky ||
                color == ClayColors.white)
            ? ClayColors.navy
            : ClayColors.white);

    final isWhite = color == ClayColors.white;
    final sphere = ClaySurface(
      color: color,
      gradient: isWhite
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFFFFF),
                Color(0xFFF8FAFF),
                Color(0xFFEBF1FA),
              ],
              stops: [0.0, 0.55, 1.0],
            )
          : null,
      isCircle: true,
      width: diameter,
      height: diameter,
      pressed: pressed,
      child: icon != null
          ? Center(
              child: Icon(
                icon,
                size: iconSize ?? (diameter * 0.5),
                color: effectiveIconColor,
              ),
            )
          : const SizedBox.shrink(),
    );

    if (!hasHaloRing) {
      return sphere;
    }

    final outerDiameter = diameter + 12.0;
    return Container(
      width: outerDiameter,
      height: outerDiameter,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ClayColors.white.withValues(alpha: 0.34),
            ClayColors.white.withValues(alpha: 0.14),
          ],
        ),
        border: Border.all(
          color: ClayColors.white.withValues(alpha: 0.28),
          width: 1.0,
        ),
      ),
      child: sphere,
    );
  }
}
