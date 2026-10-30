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
    required this.route,
    required this.semanticLabel,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color surfaceColor;
  final String route;
  final String semanticLabel;
}

const challengeCardList = [
  ChallengeCardData(
    title: AppStrings.spinWheel,
    subtitle: AppStrings.spinWheelSubtitle,
    icon: Icons.donut_large_rounded,
    surfaceColor: ClayColors.royal,
    route: AppRoutes.spinwheel,
    semanticLabel: AppStrings.spinWheelSemanticLabel,
  ),
  ChallengeCardData(
    title: AppStrings.truthOrDare,
    subtitle: AppStrings.truthOrDareSubtitle,
    icon: Icons.style_rounded,
    surfaceColor: ClayColors.indigo,
    route: AppRoutes.tod,
    semanticLabel: AppStrings.truthOrDareSemanticLabel,
  ),
];

class ChallengeCard extends StatelessWidget {
  const ChallengeCard({super.key, required this.data});

  final ChallengeCardData data;

  @override
  Widget build(BuildContext context) {
    return ClayPressable(
      onTap: () => Navigator.of(context).pushNamed(data.route),
      semanticLabel: data.semanticLabel,
      builder: (context, pressed) {
        return ClaySurface(
          color: data.surfaceColor,
          radius: ClayRadius.md,
          pressed: pressed,
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.all(ClaySpace.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ClaySphere(
                diameter: 40,
                color: ClayColors.white,
                icon: data.icon,
                iconColor: ClayColors.navy,
                iconSize: 20,
                pressed: pressed,
              ),
              const SizedBox(height: ClaySpace.s12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    data.title,
                    style: ClayText.cardTitleSm.copyWith(color: ClayColors.white),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: ClaySpace.s4),
                  Text(
                    data.subtitle,
                    style: ClayText.caption.copyWith(
                      color: ClayColors.white.withValues(alpha: 0.85),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
          cardWidth * 0.82,
          126.0 * textScale,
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
