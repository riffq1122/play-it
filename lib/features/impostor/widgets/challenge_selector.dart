import 'package:flutter/material.dart';

import '../../../core/strings/app_strings.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../models/role.dart';

class ChallengeSelector extends StatelessWidget {
  const ChallengeSelector({
    super.key,
    required this.enabled,
    required this.selectedType,
    required this.onEnabledChanged,
    required this.onTypeChanged,
  });

  final bool enabled;
  final ChallengeType selectedType;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<ChallengeType> onTypeChanged;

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
                ExcludeSemantics(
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
                        ImpostorStrings.enableChallengeLabel,
                        style: ClayText.cardTitleSm.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: ClaySpace.s4),
                      Text(
                        ImpostorStrings.enableChallengeSubtitle,
                        style: ClayText.caption.copyWith(
                          color: c.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: ClaySpace.s8),
                Switch(
                  value: enabled,
                  activeThumbColor: ClayColors.navy,
                  activeTrackColor: ClayColors.primary,
                  onChanged: onEnabledChanged,
                ),
              ],
            ),
          ),
        ),
        if (enabled) ...[
          const SizedBox(height: ClaySpace.s14),
          Text(
            ImpostorStrings.selectChallengeTypeLabel,
            style: ClayText.caption.copyWith(color: c.secondaryText),
          ),
          const SizedBox(height: ClaySpace.s10),
          Row(
            children: [
              Expanded(
                child: _ChallengeOptionCard(
                  title: AppStrings.spinWheel,
                  subtitle: AppStrings.spinWheelSubtitle,
                  icon: Icons.donut_large_rounded,
                  gradient: ClayColors.spinWheelGradient,
                  accentColor: ClayColors.lavenderDeep,
                  selected: selectedType == ChallengeType.spinWheel,
                  onTap: () => onTypeChanged(ChallengeType.spinWheel),
                ),
              ),
              const SizedBox(width: ClaySpace.s14),
              Expanded(
                child: _ChallengeOptionCard(
                  title: AppStrings.truthOrDare,
                  subtitle: AppStrings.truthOrDareSubtitle,
                  icon: Icons.style_rounded,
                  gradient: ClayColors.todGradient,
                  accentColor: ClayColors.violetDeep,
                  selected: selectedType == ChallengeType.truthOrDare,
                  onTap: () => onTypeChanged(ChallengeType.truthOrDare),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ChallengeOptionCard extends StatelessWidget {
  const _ChallengeOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.accentColor,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final Color accentColor;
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
        builder: (context, pressed) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ClayRadius.md),
              border: Border.all(
                color: selected ? ClayColors.navy : Colors.transparent,
                width: ClaySize.border,
              ),
            ),
            child: ClaySurface(
              color: accentColor,
              gradient: gradient,
              shadowColor: accentColor,
              radius: ClayRadius.md,
              pressed: pressed,
              padding: const EdgeInsets.all(ClaySpace.s14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 24),
                      ClaySphere(
                        diameter: 44,
                        color: accentColor,
                        icon: icon,
                        iconSize: 22,
                        pressed: pressed,
                      ),
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: selected
                            ? Container(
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
                            : null,
                      ),
                    ],
                  ),
                  const SizedBox(height: ClaySpace.s10),
                  Text(
                    title,
                    style: ClayText.cardTitleSm.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s4),
                  Text(
                    subtitle,
                    style: ClayText.caption.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
