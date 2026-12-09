import 'package:flutter/material.dart';

import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import 'clay_pressable.dart';
import 'clay_surface.dart';

enum ClayButtonVariant {
  primary,
  secondary,
  coral,
}

class ClayButton extends StatelessWidget {
  const ClayButton({
    super.key,
    required this.label,
    required this.onTap,
    this.semanticLabel,
    this.icon,
    this.trailingIcon,
    this.variant = ClayButtonVariant.primary,
    this.enabled = true,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final IconData? icon;
  final IconData? trailingIcon;
  final ClayButtonVariant variant;
  final bool enabled;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final isEffectiveEnabled = enabled && onTap != null;

    final Color bgColor;
    final Gradient? gradient;
    final Color shadowColor;
    final Color textColor;

    switch (variant) {
      case ClayButtonVariant.primary:
        bgColor = ClayColors.primary;
        gradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFE59E), ClayColors.primary, Color(0xFFF2AA33)],
          stops: [0.0, 0.55, 1.0],
        );
        shadowColor = ClayColors.amberDeep;
        textColor = ClayColors.navy;
        break;
      case ClayButtonVariant.secondary:
        bgColor = ClayColors.white;
        gradient = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF6F9FF), Color(0xFFEAF0FA)],
          stops: [0.0, 0.55, 1.0],
        );
        shadowColor = ClayColors.skyDeep;
        textColor = c.ink;
        break;
      case ClayButtonVariant.coral:
        bgColor = ClayColors.coralLight;
        gradient = ClayColors.impostorGradient;
        shadowColor = ClayColors.coralDeep;
        textColor = c.ink;
        break;
    }

    Widget buildSurface(bool pressed) {
      final content = Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            ExcludeSemantics(
              child: Icon(icon, size: 20, color: textColor),
            ),
            const SizedBox(width: ClaySpace.s8),
          ],
          Flexible(
            child: Text(
              label,
              style: ClayText.buttonLg.copyWith(color: textColor),
              textAlign: TextAlign.center,
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: ClaySpace.s8),
            ExcludeSemantics(
              child: Icon(trailingIcon, size: 20, color: textColor),
            ),
          ],
        ],
      );

      return ClaySurface(
        color: bgColor,
        gradient: gradient,
        shadowColor: shadowColor,
        radius: ClayRadius.md,
        pressed: pressed,
        width: expand ? double.infinity : null,
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpace.s20,
          vertical: ClaySpace.s14,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 24),
          child: Center(child: content),
        ),
      );
    }

    if (!isEffectiveEnabled) {
      return Semantics(
        button: true,
        enabled: false,
        label: semanticLabel ?? label,
        excludeSemantics: true,
        child: Opacity(
          opacity: 0.5,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: ClaySize.minTouch,
              minHeight: ClaySize.minTouch,
            ),
            child: buildSurface(false),
          ),
        ),
      );
    }

    return ClayPressable(
      onTap: onTap!,
      semanticLabel: semanticLabel ?? label,
      builder: (context, pressed) => buildSurface(pressed),
    );
  }
}
