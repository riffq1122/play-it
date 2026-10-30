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

class GameCardData {
  const GameCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.sphereColor,
    required this.iconColor,
    required this.route,
    required this.semanticLabel,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color sphereColor;
  final Color iconColor;
  final String route;
  final String semanticLabel;
}

const gameCardList = [
  GameCardData(
    title: AppStrings.ludo,
    subtitle: AppStrings.ludoSubtitle,
    icon: Icons.casino_rounded,
    sphereColor: ClayColors.red,
    iconColor: ClayColors.white,
    route: AppRoutes.ludo,
    semanticLabel: AppStrings.ludoSemanticLabel,
  ),
  GameCardData(
    title: AppStrings.barricade,
    subtitle: AppStrings.barricadeSubtitle,
    icon: Icons.shield_rounded,
    sphereColor: ClayColors.primary,
    iconColor: ClayColors.navy,
    route: AppRoutes.barricade,
    semanticLabel: AppStrings.barricadeSemanticLabel,
  ),
  GameCardData(
    title: AppStrings.handSlap,
    subtitle: AppStrings.handSlapSubtitle,
    icon: Icons.back_hand_rounded,
    sphereColor: ClayColors.sky,
    iconColor: ClayColors.navy,
    route: AppRoutes.handslap,
    semanticLabel: AppStrings.handSlapSemanticLabel,
  ),
  GameCardData(
    title: AppStrings.impostor,
    subtitle: AppStrings.impostorSubtitle,
    icon: Icons.person_search_rounded,
    sphereColor: ClayColors.royal,
    iconColor: ClayColors.white,
    route: AppRoutes.impostor,
    semanticLabel: AppStrings.impostorSemanticLabel,
  ),
];

class GameCard extends StatelessWidget {
  const GameCard({super.key, required this.data});

  final GameCardData data;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClayPressable(
      onTap: () => Navigator.of(context).pushNamed(data.route),
      semanticLabel: data.semanticLabel,
      builder: (context, pressed) {
        return ClaySurface(
          color: c.surfaceRaised,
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
                diameter: 44,
                color: data.sphereColor,
                icon: data.icon,
                iconColor: data.iconColor,
                iconSize: 22,
                pressed: pressed,
              ),
              const SizedBox(height: ClaySpace.s12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    data.title,
                    style: ClayText.cardTitle.copyWith(color: c.ink),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: ClaySpace.s4),
                  Text(
                    data.subtitle,
                    style: ClayText.caption.copyWith(color: c.secondaryText),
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

class GameGrid extends StatelessWidget {
  const GameGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final availableWidth = constraints.maxWidth;
        const gap = ClaySpace.s14;
        final cardWidth = (availableWidth - gap) / 2;

        final targetHeight = math.max(
          cardWidth * 0.94,
          (ClaySize.cardMinHeight + 6) * textScale,
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: targetHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: GameCard(data: gameCardList[0])),
                  const SizedBox(width: gap),
                  Expanded(child: GameCard(data: gameCardList[1])),
                ],
              ),
            ),
            const SizedBox(height: gap),
            SizedBox(
              height: targetHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: GameCard(data: gameCardList[2])),
                  const SizedBox(width: gap),
                  Expanded(child: GameCard(data: gameCardList[3])),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
