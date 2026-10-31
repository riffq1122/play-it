import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/strings/app_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_pressable.dart';
import '../../widgets/clay/clay_sphere.dart';
import '../../widgets/clay/clay_surface.dart';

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

const challengeCardList = [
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
          height: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: ClaySpace.s12,
            vertical: ClaySpace.s14,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ClaySphere(
                diameter: 44,
                color: data.surfaceColor,
                icon: data.icon,
                iconColor: ClayColors.white,
                iconSize: 22,
                pressed: pressed,
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    data.title,
                    style: ClayText.cardTitleSm.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: ClayColors.white.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(ClayRadius.pill),
                    ),
                    child: Text(
                      data.subtitle,
                      style: ClayText.caption.copyWith(color: c.ink),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final availableWidth = constraints.maxWidth;
        const gap = ClaySpace.s14;
        final cardWidth = (availableWidth - gap) / 2;

        final targetHeight = math.max(
          cardWidth * 0.90,
          144.0 * textScale,
        );

        return SizedBox(
          height: targetHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ChallengeCard(data: challengeCardList[0])),
              const SizedBox(width: gap),
              Expanded(child: ChallengeCard(data: challengeCardList[1])),
            ],
          ),
        );
      },
    );
  }
}
