import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/app_locale.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/strings/tod_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_responsive.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../settings/providers/settings_controller.dart';
import '../../tod/providers/tod_bank_controller.dart';
import '../section_heading.dart';
import '../word_bank_card.dart';

/// Halaman hub untuk mengelola Bank Kata Impostor dan Bank Kartu Truth or Dare.
class WordBankHubPage extends StatelessWidget {
  const WordBankHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.select<SettingsController, AppLanguage>((s) => s.language);
    final c = context.clay;
    final r = ClayResponsive.of(context);
    final totalTod = context.watch<TodBankController>().totalCount;

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ClaySize.maxContentWidth),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: r.pageScrollPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EntranceAnimation(
                index: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.bankHubTitle,
                      style: ClayText.headline.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: ClaySpace.s4),
                    Text(
                      AppStrings.bankHubSubtitle,
                      style: ClayText.caption.copyWith(color: c.secondaryText),
                    ),
                  ],
                ),
              ),
              SizedBox(height: r.sectionGap),
              EntranceAnimation(
                index: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(AppStrings.bankCollectionLabel),
                    const SizedBox(height: ClaySpace.s10),
                    const WordBankCard(),
                    const SizedBox(height: ClaySpace.s12),
                    BankCollectionCard(
                      title: TodStrings.todBankMenuTitle,
                      subtitle: TodStrings.todBankMenuSubtitle,
                      countLabel: AppStrings.todBankCountChip(totalTod),
                      semanticLabel: TodStrings.todBankMenuSemanticLabel,
                      icon: Icons.style_rounded,
                      accentColor: ClayColors.violetDeep,
                      gradient: ClayColors.todGradient,
                      onTap: () =>
                          Navigator.of(context).pushNamed(AppRoutes.todBank),
                    ),
                  ],
                ),
              ),
              SizedBox(height: r.sectionGap),
              EntranceAnimation(
                index: 2,
                child: ClaySurface(
                  color: c.surface,
                  shadowColor: ClayColors.skyDeep,
                  radius: ClayRadius.md,
                  padding: const EdgeInsets.all(ClaySpace.s16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: ClaySphere(
                          diameter: r.bannerSphereSize,
                          color: ClayColors.skyDeep,
                          icon: Icons.info_rounded,
                          iconColor: ClayColors.white,
                          iconSize: r.bannerIconSize,
                        ),
                      ),
                      const SizedBox(width: ClaySpace.s14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppStrings.localNoteTitle,
                              style: ClayText.cardTitle.copyWith(color: c.ink),
                            ),
                            const SizedBox(height: ClaySpace.s4),
                            Text(
                              AppStrings.localNoteBody,
                              style: ClayText.caption.copyWith(
                                color: c.secondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
