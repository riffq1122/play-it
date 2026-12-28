import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/strings/app_locale.dart';
import '../../core/strings/app_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_responsive.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_pressable.dart';
import '../../widgets/clay/clay_sphere.dart';
import '../../widgets/clay/clay_surface.dart';
import '../settings/providers/settings_controller.dart';

class ChallengeCardData {
  const ChallengeCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.surfaceColor,
    required this.gradient,
    required this.route,
    required this.semanticLabel,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color surfaceColor;
  final LinearGradient gradient;
  final String route;
  final String semanticLabel;
}

List<ChallengeCardData> get challengeCardList => [
  ChallengeCardData(
    title: AppStrings.spinWheel,
    subtitle: AppStrings.spinWheelSubtitle,
    icon: Icons.donut_large_rounded,
    surfaceColor: ClayColors.lavenderDeep,
    gradient: ClayColors.spinWheelGradient,
    route: AppRoutes.spinwheel,
    semanticLabel: AppStrings.spinWheelSemanticLabel,
  ),
  ChallengeCardData(
    title: AppStrings.truthOrDare,
    subtitle: AppStrings.truthOrDareSubtitle,
    icon: Icons.style_rounded,
    surfaceColor: ClayColors.violetDeep,
    gradient: ClayColors.todGradient,
    route: AppRoutes.tod,
    semanticLabel: AppStrings.truthOrDareSemanticLabel,
  ),
];

class ChallengeCard extends StatelessWidget {
  const ChallengeCard({super.key, required this.data});

  final ChallengeCardData data;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final r = ClayResponsive.of(context);

    return ClayPressable(
      onTap: () => Navigator.of(context).pushNamed(data.route),
      semanticLabel: data.semanticLabel,
      builder: (context, pressed) {
        return ClaySurface(
          color: data.surfaceColor,
          gradient: data.gradient,
          shadowColor: data.surfaceColor,
          radius: ClayRadius.md,
          pressed: pressed,
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: ClaySpace.s16,
            vertical: ClaySpace.s14,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClaySphere(
                diameter: r.bannerSphereSize,
                color: data.surfaceColor,
                icon: data.icon,
                iconColor: ClayColors.white,
                iconSize: r.bannerIconSize,
                pressed: pressed,
              ),
              const SizedBox(width: ClaySpace.s14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      data.title,
                      style: ClayText.cardTitle.copyWith(color: c.ink),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: ClaySpace.s6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ClaySpace.s10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: ClayColors.white.withValues(alpha: 0.68),
                        borderRadius: BorderRadius.circular(ClayRadius.pill),
                      ),
                      child: Text(
                        data.subtitle,
                        style: ClayText.caption.copyWith(color: c.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: ClaySpace.s8),
              ExcludeSemantics(
                child: ClaySphere(
                  diameter: 36,
                  color: ClayColors.white,
                  icon: Icons.chevron_right_rounded,
                  iconColor: ClayColors.navy,
                  iconSize: 20,
                  pressed: pressed,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ChallengeRow extends StatelessWidget {
  const ChallengeRow({super.key});

  @override
  Widget build(BuildContext context) {
    context.select<SettingsController?, AppLanguage?>((s) => s?.language);
    final cards = challengeCardList;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ChallengeCard(data: cards[0]),
        const SizedBox(height: ClaySpace.s12),
        ChallengeCard(data: cards[1]),
      ],
    );
  }
}
