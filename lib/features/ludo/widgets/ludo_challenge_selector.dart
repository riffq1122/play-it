import 'package:flutter/material.dart';

import '../../../core/strings/app_strings.dart';
import '../../../core/strings/ludo_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/clay_switch.dart';
import '../models/ludo_models.dart';

class LudoChallengeSelector extends StatelessWidget {
  const LudoChallengeSelector({
    super.key,
    required this.enabled,
    required this.selectedType,
    required this.onEnabledChanged,
    required this.onTypeSelected,
  });

  final bool enabled;
  final LudoChallengeType selectedType;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<LudoChallengeType> onTypeSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: ClaySurface(
            color: c.surface,
            radius: ClayRadius.md,
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s16,
              vertical: ClaySpace.s12,
            ),
            child: Row(
              children: [
                const ExcludeSemantics(
                  child: ClaySphere(
                    diameter: 40,
                    color: ClayColors.lavenderDeep,
                    icon: Icons.emoji_events_rounded,
                    iconSize: 20,
                  ),
                ),
                const SizedBox(width: ClaySpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        LudoStrings.enableChallengeLabel,
                        style: ClayText.cardTitleSm.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: ClaySpace.s4),
                      Text(
                        LudoStrings.enableChallengeSubtitle,
                        style: ClayText.caption.copyWith(
                          color: c.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: ClaySpace.s8),
                ClaySwitch(
                  value: enabled,
                  onChanged: onEnabledChanged,
                  semanticLabel: LudoStrings.enableChallengeLabel,
                ),
              ],
            ),
          ),
        ),
        if (enabled) ...[
          const SizedBox(height: ClaySpace.s14),
          Text(
            LudoStrings.selectChallengeTypeLabel,
            style: ClayText.caption.copyWith(color: c.secondaryText),
          ),
          const SizedBox(height: ClaySpace.s10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _ChallengeTypeCard(
                    title: AppStrings.spinWheel,
                    subtitle: AppStrings.spinWheelSubtitle,
                    icon: Icons.donut_large_rounded,
                    accentColor: ClayColors.lavenderDeep,
                    gradient: ClayColors.spinWheelGradient,
                    selected: selectedType == LudoChallengeType.spinWheel,
                    onTap: () => onTypeSelected(LudoChallengeType.spinWheel),
                  ),
                ),
                const SizedBox(width: ClaySpace.s14),
                Expanded(
                  child: _ChallengeTypeCard(
                    title: AppStrings.truthOrDare,
                    subtitle: AppStrings.truthOrDareSubtitle,
                    icon: Icons.style_rounded,
                    accentColor: ClayColors.violetDeep,
                    gradient: ClayColors.todGradient,
                    selected: selectedType == LudoChallengeType.tod,
                    onTap: () => onTypeSelected(LudoChallengeType.tod),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ChallengeTypeCard extends StatelessWidget {
  const _ChallengeTypeCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.gradient,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final LinearGradient gradient;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Semantics(
      selected: selected,
      child: ClayPressable(
        onTap: onTap,
        semanticLabel: '$title, $subtitle',
        builder: (context, pressed) => Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ClayRadius.md),
            border: Border.all(
              color: selected ? ClayColors.navy : Colors.transparent,
              width: ClaySize.border,
            ),
          ),
          child: ClaySurface(
            color: selected ? accentColor : c.surface,
            gradient: selected ? gradient : null,
            shadowColor: selected ? accentColor : null,
            radius: ClayRadius.md,
            pressed: pressed,
            padding: const EdgeInsets.all(ClaySpace.s14),
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 24),
                    ClaySphere(
                      diameter: 44,
                      color: selected ? accentColor : c.well,
                      icon: icon,
                      iconColor: selected ? ClayColors.white : c.secondaryText,
                      iconSize: 22,
                    ),
                    if (selected)
                      Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: ClayColors.navy,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: ClayColors.white,
                        ),
                      )
                    else
                      const SizedBox(width: 24),
                  ],
                ),
                const SizedBox(height: ClaySpace.s10),
                Text(
                  title,
                  style: ClayText.cardTitleSm.copyWith(
                    color: selected ? c.ink : c.secondaryText,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClaySpace.s4),
                Text(
                  subtitle,
                  style: ClayText.caption.copyWith(
                    color: selected ? c.ink : c.secondaryText,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
