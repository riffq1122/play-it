import 'package:flutter/material.dart';

import '../../../core/strings/app_strings.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/clay_switch.dart';

class ChallengeSelector extends StatelessWidget {
  const ChallengeSelector({
    super.key,
    required this.enabled,
    required this.onEnabledChanged,
  });

  final bool enabled;
  final ValueChanged<bool> onEnabledChanged;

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
                ClaySwitch(
                  value: enabled,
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
          const Row(
            children: [
              Expanded(
                child: _ChallengePlaceholderCard(
                  title: AppStrings.spinWheel,
                  subtitle: AppStrings.spinWheelSubtitle,
                  icon: Icons.donut_large_rounded,
                ),
              ),
              SizedBox(width: ClaySpace.s14),
              Expanded(
                child: _ActiveTodChallengeCard(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ActiveTodChallengeCard extends StatelessWidget {
  const _ActiveTodChallengeCard();

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Semantics(
      selected: true,
      label: '${AppStrings.truthOrDare}, ${AppStrings.truthOrDareSubtitle}',
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(ClayRadius.md),
          border: Border.all(
            color: ClayColors.navy,
            width: ClaySize.border,
          ),
        ),
        child: ClaySurface(
          color: ClayColors.violetDeep,
          gradient: ClayColors.todGradient,
          shadowColor: ClayColors.violetDeep,
          radius: ClayRadius.md,
          padding: const EdgeInsets.all(ClaySpace.s14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(width: 24),
                  const ClaySphere(
                    diameter: 44,
                    color: ClayColors.violetDeep,
                    icon: Icons.style_rounded,
                    iconColor: ClayColors.white,
                    iconSize: 22,
                  ),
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
                  ),
                ],
              ),
              const SizedBox(height: ClaySpace.s10),
              Text(
                AppStrings.truthOrDare,
                style: ClayText.cardTitleSm.copyWith(color: c.ink),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: ClaySpace.s4),
              Text(
                AppStrings.truthOrDareSubtitle,
                style: ClayText.caption.copyWith(color: c.ink),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChallengePlaceholderCard extends StatelessWidget {
  const _ChallengePlaceholderCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Semantics(
      enabled: false,
      label: '$title, $subtitle, ${AppStrings.comingSoon}',
      excludeSemantics: true,
      child: Opacity(
        opacity: 0.65,
        child: ClaySurface(
          color: c.well,
          radius: ClayRadius.md,
          padding: const EdgeInsets.all(ClaySpace.s14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClaySphere(
                diameter: 44,
                color: c.secondaryText,
                icon: icon,
                iconColor: ClayColors.white,
                iconSize: 22,
              ),
              const SizedBox(height: ClaySpace.s10),
              Text(
                title,
                style: ClayText.cardTitleSm.copyWith(color: c.secondaryText),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: ClaySpace.s4),
              Text(
                subtitle,
                style: ClayText.caption.copyWith(color: c.secondaryText),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: ClaySpace.s8),
              ClayBadge(
                text: AppStrings.comingSoon,
                backgroundColor: ClayColors.white,
                textColor: c.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
