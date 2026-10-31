import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/strings/app_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_badge.dart';
import '../../widgets/clay/clay_pressable.dart';
import '../../widgets/clay/clay_sphere.dart';
import '../../widgets/clay/clay_surface.dart';

class FeaturedGameCard extends StatelessWidget {
  const FeaturedGameCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClayPressable(
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.ludo),
      semanticLabel: AppStrings.featuredHeroSemanticLabel,
      builder: (context, pressed) {
        return ClaySurface(
          color: ClayColors.lavenderDeep,
          gradient: ClayColors.heroGradient,
          shadowColor: ClayColors.lavenderDeep,
          radius: ClayRadius.lg,
          pressed: pressed,
          padding: const EdgeInsets.all(ClaySpace.s20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Left Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Badge: Game unggulan
                    const ClayBadge(
                      text: AppStrings.featuredBadge,
                      backgroundColor: ClayColors.white,
                      textColor: ClayColors.navy,
                    ),
                    const SizedBox(height: ClaySpace.s12),
                    Text(
                      AppStrings.featuredTitle,
                      style: ClayText.headline.copyWith(
                        color: c.ink,
                      ),
                    ),
                    const SizedBox(height: ClaySpace.s12),
                    // Compact Primary Button
                    _PlayNowButton(parentPressed: pressed),
                  ],
                ),
              ),

              const SizedBox(width: ClaySpace.s16),

              // Right: 2x2 Player Spheres raised white clay box (like "Today's workout" inner card)
              ClaySurface(
                color: ClayColors.white,
                shadowColor: ClayColors.lavenderDeep,
                radius: ClayRadius.md,
                padding: const EdgeInsets.all(ClaySpace.s12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        ClaySphere(diameter: 28, color: ClayColors.player1),
                        SizedBox(width: ClaySpace.s8),
                        ClaySphere(diameter: 28, color: ClayColors.player2),
                      ],
                    ),
                    const SizedBox(height: ClaySpace.s8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        ClaySphere(diameter: 28, color: ClayColors.player3),
                        SizedBox(width: ClaySpace.s8),
                        ClaySphere(diameter: 28, color: ClayColors.player4),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PlayNowButton extends StatelessWidget {
  const _PlayNowButton({required this.parentPressed});

  final bool parentPressed;

  @override
  Widget build(BuildContext context) {
    return ClaySurface(
      color: ClayColors.coralDeep,
      shadowColor: ClayColors.coralDeep,
      radius: ClayRadius.pill,
      pressed: parentPressed,
      padding: const EdgeInsets.symmetric(
        horizontal: ClaySpace.s16,
        vertical: 10,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppStrings.playNow,
              style: ClayText.button.copyWith(color: ClayColors.white),
            ),
            const SizedBox(width: ClaySpace.s8),
            Container(
              width: 20,
              height: 20,
              decoration: const BoxDecoration(
                color: ClayColors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                size: 14,
                color: ClayColors.coralDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
