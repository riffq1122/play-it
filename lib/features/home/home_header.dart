import 'package:flutter/material.dart';

import '../../core/strings/app_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_badge.dart';
import '../../widgets/clay/clay_surface.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Left: App Logo & Titles
        Expanded(
          child: Row(
            children: [
              ClaySurface(
                color: ClayColors.royal,
                shadowColor: ClayColors.royal,
                radius: ClayRadius.sm,
                width: 48,
                height: 48,
                child: const Center(
                  child: Icon(
                    Icons.sports_esports_rounded,
                    color: ClayColors.white,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: ClaySpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppStrings.appName,
                      style: ClayText.headline.copyWith(color: c.ink),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      AppStrings.appSubtitle,
                      style: ClayText.caption.copyWith(color: c.secondaryText),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: ClaySpace.s8),

        // Right: Status Badge (Party on)

        // Spec 3.1: Non-interactive, status dot is an 8dp navy circle, NOT an emoji
        ClayBadge(
          text: AppStrings.statusBadge,
          backgroundColor: ClayColors.sky,
          textColor: ClayColors.navy,
          excludeSemantics: true,
          leading: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: ClayColors.navy,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}
