import 'package:flutter/material.dart';

import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../logic/role_assigner.dart';

class PlayerCountStepper extends StatelessWidget {
  const PlayerCountStepper({
    super.key,
    required this.count,
    required this.onChanged,
  });

  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final canDecrement = count > RoleAssigner.minPlayers;
    final canIncrement = count < RoleAssigner.maxPlayers;

    return ClaySurface(
      color: ClayColors.skyLight,
      gradient: ClayColors.ludoGradient,
      shadowColor: ClayColors.skyDeep,
      radius: ClayRadius.md,
      padding: const EdgeInsets.all(ClaySpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StepButton(
                icon: Icons.remove_rounded,
                semanticLabel: ImpostorStrings.decreasePlayerSemanticLabel,
                enabled: canDecrement,
                onTap: () => onChanged(count - 1),
              ),
              Expanded(
                child: Semantics(
                  label: ImpostorStrings.playerCountLabel,
                  value: ImpostorStrings.playerCountValue(count),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$count',
                        style: ClayText.headline.copyWith(color: c.ink),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: ClaySpace.s4),
                      Text(
                        ImpostorStrings.playerCountValue(count),
                        style: ClayText.caption.copyWith(color: c.ink),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              _StepButton(
                icon: Icons.add_rounded,
                semanticLabel: ImpostorStrings.increasePlayerSemanticLabel,
                enabled: canIncrement,
                onTap: () => onChanged(count + 1),
              ),
            ],
          ),
          const SizedBox(height: ClaySpace.s12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s12,
              vertical: ClaySpace.s8,
            ),
            decoration: BoxDecoration(
              color: ClayColors.white.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(ClayRadius.pill),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.groups_rounded,
                    size: 18,
                    color: c.ink,
                  ),
                ),
                const SizedBox(width: ClaySpace.s8),
                Flexible(
                  child: Text(
                    ImpostorStrings.roleCompositionInfo(count),
                    style: ClayText.caption.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.icon,
    required this.semanticLabel,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    Widget buildSurface(bool pressed) {
      return ClaySurface(
        color: ClayColors.white,
        shadowColor: ClayColors.skyDeep,
        radius: ClayRadius.sm,
        pressed: pressed,
        width: ClaySize.minTouch,
        height: ClaySize.minTouch,
        child: Center(
          child: ExcludeSemantics(
            child: Icon(
              icon,
              size: 24,
              color: c.ink,
            ),
          ),
        ),
      );
    }

    if (!enabled) {
      return Semantics(
        button: true,
        enabled: false,
        label: semanticLabel,
        excludeSemantics: true,
        child: Opacity(
          opacity: 0.45,
          child: buildSurface(false),
        ),
      );
    }

    return ClayPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      builder: (context, pressed) => buildSurface(pressed),
    );
  }
}
