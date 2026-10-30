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
  });

  final double diameter;
  final Color color;
  final IconData? icon;
  final Color? iconColor;
  final double? iconSize;
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    Color effectiveIconColor =
        iconColor ??
        ((color == ClayColors.primary ||
                color == ClayColors.sky ||
                color == ClayColors.white)
            ? ClayColors.navy
            : ClayColors.white);

    return ClaySurface(
      color: color,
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
  }
}
