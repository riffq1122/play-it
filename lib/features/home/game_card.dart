import 'dart:math' as math;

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

class GameCardData {
  const GameCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.accentColor,
    required this.route,
    required this.semanticLabel,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final Color accentColor;
  final String route;
  final String semanticLabel;
}

List<GameCardData> get gameCardList => [
  GameCardData(
    title: AppStrings.ludo,
    subtitle: AppStrings.ludoSubtitle,
    icon: Icons.casino_rounded,
    gradient: ClayColors.handSlapGradient,
    accentColor: ClayColors.skyDeep,
    route: AppRoutes.ludo,
    semanticLabel: AppStrings.ludoSemanticLabel,
  ),
  GameCardData(
    title: AppStrings.barricade,
    subtitle: AppStrings.barricadeSubtitle,
    icon: Icons.shield_rounded,
    gradient: ClayColors.impostorGradient,
    accentColor: ClayColors.mintDeep,
    route: AppRoutes.barricade,
    semanticLabel: AppStrings.barricadeSemanticLabel,
  ),
  GameCardData(
    title: AppStrings.handSlap,
    subtitle: AppStrings.handSlapSubtitle,
    icon: Icons.back_hand_rounded,
    gradient: ClayColors.barricadeGradient,
    accentColor: ClayColors.amberDeep,
    route: AppRoutes.handslap,
    semanticLabel: AppStrings.handSlapSemanticLabel,
  ),
  GameCardData(
    title: AppStrings.impostor,
    subtitle: AppStrings.impostorSubtitle,
    icon: Icons.person_search_rounded,
    gradient: ClayColors.ludoGradient,
    accentColor: ClayColors.coralDeep,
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
    final r = ClayResponsive.of(context);

    return ClayPressable(
      onTap: () => Navigator.of(context).pushNamed(data.route),
      semanticLabel: data.semanticLabel,
      builder: (context, pressed) {
        return ClaySurface(
          color: data.accentColor,
          gradient: data.gradient,
          shadowColor: data.accentColor,
          radius: ClayRadius.md,
          pressed: pressed,
          width: double.infinity,
          height: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: r.isCompactWidth ? ClaySpace.s12 : ClaySpace.s14,
            vertical: ClaySpace.s14,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ClaySphere(
                diameter: r.gameSphereSize,
                color: data.accentColor,
                icon: data.icon,
                iconColor: ClayColors.white,
                iconSize: r.gameIconSize,
                pressed: pressed,
              ),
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
    context.select<SettingsController?, AppLanguage?>((s) => s?.language);
    final r = ClayResponsive.of(context);
    final cards = gameCardList;

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final availableWidth = constraints.maxWidth;
        final gap = r.gridGap;
        final cardWidth = (availableWidth - gap) / 2;

        final targetHeight = math.max(
          cardWidth * 0.94,
          (r.isCompactWidth ? 140.0 : 150.0) * textScale,
        );

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: targetHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: GameCard(data: cards[0])),
                  SizedBox(width: gap),
                  Expanded(child: GameCard(data: cards[1])),
                ],
              ),
            ),
            SizedBox(height: gap),
            SizedBox(
              height: targetHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: GameCard(data: cards[2])),
                  SizedBox(width: gap),
                  Expanded(child: GameCard(data: cards[3])),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
