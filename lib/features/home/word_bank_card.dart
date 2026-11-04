import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/strings/app_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_pressable.dart';
import '../../widgets/clay/clay_sphere.dart';
import '../../widgets/clay/clay_surface.dart';
import '../impostor/providers/word_bank_controller.dart';

class WordBankCard extends StatelessWidget {
  const WordBankCard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final totalPairs = context.watch<WordBankController>().totalCount;

    return ClayPressable(
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.wordBank),
      semanticLabel: AppStrings.wordBankSemanticLabel,
      builder: (context, pressed) {
        return ClaySurface(
          color: ClayColors.coralDeep,
          gradient: ClayColors.ludoGradient,
          shadowColor: ClayColors.coralDeep,
          radius: ClayRadius.md,
          pressed: pressed,
          padding: const EdgeInsets.all(ClaySpace.s16),
          child: Row(
            children: [
              ClaySphere(
                diameter: 48,
                color: ClayColors.coralDeep,
                icon: Icons.menu_book_rounded,
                iconColor: ClayColors.white,
                iconSize: 24,
                pressed: pressed,
              ),
              const SizedBox(width: ClaySpace.s14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.wordBankTitle,
                      style: ClayText.cardTitle.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: ClaySpace.s4),
                    Text(
                      AppStrings.wordBankSubtitle,
                      style: ClayText.caption.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: ClaySpace.s8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ClaySpace.s10,
                        vertical: ClaySpace.s4,
                      ),
                      decoration: BoxDecoration(
                        color: ClayColors.white.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(ClayRadius.pill),
                      ),
                      child: Text(
                        AppStrings.wordBankCountChip(totalPairs),
                        style: ClayText.caption.copyWith(color: c.ink),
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
                  icon: Icons.arrow_forward_rounded,
                  iconColor: ClayColors.navy,
                  iconSize: 18,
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
