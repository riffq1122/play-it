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
import '../impostor/providers/word_bank_controller.dart';
import '../settings/providers/settings_controller.dart';

/// Kartu koleksi bank kata/kartu bergaya clay horizontal.
class BankCollectionCard extends StatelessWidget {
  const BankCollectionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.countLabel,
    required this.semanticLabel,
    required this.icon,
    required this.accentColor,
    required this.gradient,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String countLabel;
  final String semanticLabel;
  final IconData icon;
  final Color accentColor;
  final LinearGradient gradient;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final r = ClayResponsive.of(context);

    return ClayPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      builder: (context, pressed) {
        return ClaySurface(
          color: accentColor,
          gradient: gradient,
          shadowColor: accentColor,
          radius: ClayRadius.md,
          pressed: pressed,
          padding: const EdgeInsets.all(ClaySpace.s16),
          child: Row(
            children: [
              ClaySphere(
                diameter: r.gameSphereSize,
                color: accentColor,
                icon: icon,
                iconColor: ClayColors.white,
                iconSize: r.gameIconSize,
                pressed: pressed,
              ),
              const SizedBox(width: ClaySpace.s14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: ClayText.cardTitle.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: ClaySpace.s4),
                    Text(
                      subtitle,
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
                        countLabel,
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
                  icon: Icons.chevron_right_rounded,
                  iconColor: ClayColors.navy,
                  iconSize: 20,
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

class WordBankCard extends StatelessWidget {
  const WordBankCard({super.key});

  @override
  Widget build(BuildContext context) {
    context.select<SettingsController?, AppLanguage?>((s) => s?.language);
    final totalPairs = context.watch<WordBankController>().totalCount;

    return BankCollectionCard(
      title: AppStrings.wordBankTitle,
      subtitle: AppStrings.wordBankSubtitle,
      countLabel: AppStrings.wordBankCountChip(totalPairs),
      semanticLabel: AppStrings.wordBankSemanticLabel,
      icon: Icons.menu_book_rounded,
      accentColor: ClayColors.coralDeep,
      gradient: ClayColors.ludoGradient,
      onTap: () => Navigator.of(context).pushNamed(AppRoutes.wordBank),
    );
  }
}
