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
    return ClayPressable(
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.ludo),
      semanticLabel: AppStrings.featuredHeroSemanticLabel,
      builder: (context, pressed) {
        return ClaySurface(
          color: ClayColors.royal,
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
                    // Badge: Game unggulan (White clay, navy text - amber strictly forbidden here)
                    const ClayBadge(
                      text: AppStrings.featuredBadge,
                      backgroundColor: ClayColors.white,
                      textColor: ClayColors.navy,
                    ),
                    const SizedBox(height: ClaySpace.s12),
                    Text(
                      AppStrings.featuredTitle,
                      style: ClayText.headline.copyWith(
                        color: ClayColors.white,
                      ),
                    ),
                    const SizedBox(height: ClaySpace.s12),
                    // Compact Primary Button (Amber, navy text)
                    _PlayNowButton(parentPressed: pressed),
                  ],
                ),
              ),

              const SizedBox(width: ClaySpace.s16),

              // Right: 2x2 Player Spheres container
              ClaySurface(
                color: ClayColors.white,
                radius: ClayRadius.md,
                padding: const EdgeInsets.all(ClaySpace.s10),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        ClaySphere(diameter: 30, color: ClayColors.player1),
                        SizedBox(width: ClaySpace.s8),
                        ClaySphere(diameter: 30, color: ClayColors.player2),
                      ],
                    ),
                    const SizedBox(height: ClaySpace.s8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        ClaySphere(diameter: 30, color: ClayColors.player3),
                        SizedBox(width: ClaySpace.s8),
                        ClaySphere(diameter: 30, color: ClayColors.player4),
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
      color: ClayColors.primary,
      radius: ClayRadius.md,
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
              style: ClayText.button.copyWith(color: ClayColors.navy),
            ),
            const SizedBox(width: ClaySpace.s8),
            const Icon(
              Icons.arrow_forward_rounded,
              size: 16,
              color: ClayColors.navy,
            ),
          ],
        ),
      ),
    );
  }
}
