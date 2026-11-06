import 'package:flutter/material.dart';

import '../../core/strings/app_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_pressable.dart';
import '../../widgets/clay/clay_surface.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // App Logo & Titles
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
        const SizedBox(width: ClaySpace.s12),
        Builder(
          builder: (scaffoldContext) => ClayPressable(
            onTap: () => Scaffold.of(scaffoldContext).openDrawer(),
            semanticLabel: AppStrings.openMenuSemanticLabel,
            builder: (context, pressed) => ClaySurface(
              color: ClayColors.white,
              shadowColor: ClayColors.skyDeep,
              radius: ClayRadius.sm,
              pressed: pressed,
              width: ClaySize.minTouch,
              height: ClaySize.minTouch,
              child: Center(
                child: ExcludeSemantics(
                  child: Icon(
                    Icons.menu_rounded,
                    size: 22,
                    color: c.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
