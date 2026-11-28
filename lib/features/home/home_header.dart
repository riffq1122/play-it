import 'package:flutter/material.dart';

import '../../core/strings/app_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_responsive.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_surface.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final r = ClayResponsive.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClaySurface(
          color: ClayColors.royal,
          shadowColor: ClayColors.royal,
          radius: ClayRadius.sm,
          width: r.logoSize,
          height: r.logoSize,
          child: Center(
            child: Icon(
              Icons.sports_esports_rounded,
              color: ClayColors.white,
              size: r.logoIconSize,
            ),
          ),
        ),
        const SizedBox(width: ClaySpace.s12),
        Expanded(
          child: Text(
            AppStrings.appName,
            style: ClayText.headline.copyWith(color: c.ink),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
