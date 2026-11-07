import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../core/strings/app_strings.dart';
import '../../core/strings/tod_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_pressable.dart';
import '../../widgets/clay/clay_sphere.dart';
import '../../widgets/clay/clay_surface.dart';
import '../../widgets/clay/entrance_animation.dart';
import 'challenge_card.dart';
import 'featured_game_card.dart';
import 'game_card.dart';
import 'home_header.dart';
import 'section_heading.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Scaffold(
      backgroundColor: c.background,
      endDrawer: const _HomeDrawer(),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ClaySize.maxContentWidth,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.all(ClaySpace.s20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Header (Index 0)
                  const EntranceAnimation(index: 0, child: HomeHeader()),

                  const SizedBox(height: ClaySpace.s20),

                  // 2. Featured Game Banner: Ludo (Index 1)
                  const EntranceAnimation(index: 1, child: FeaturedGameCard()),

                  const SizedBox(height: ClaySpace.s20),

                  // 3. Section: PILIH PERMAINAN (Index 2)
                  EntranceAnimation(
                    index: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        SectionLabel(AppStrings.chooseGame),
                        SizedBox(height: ClaySpace.s10),
                        GameGrid(),
                      ],
                    ),
                  ),

                  const SizedBox(height: ClaySpace.s20),

                  // 4. Section: Tantangan (Index 3)
                  EntranceAnimation(
                    index: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        SectionTitle(AppStrings.challenges),
                        SizedBox(height: ClaySpace.s10),
                        ChallengeRow(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeDrawer extends StatelessWidget {
  const _HomeDrawer();

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Drawer(
      backgroundColor: c.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(ClaySpace.s20),
          children: [
            DrawerHeader(
              margin: const EdgeInsets.only(bottom: ClaySpace.s16),
              padding: const EdgeInsets.all(ClaySpace.s20),
              decoration: BoxDecoration(
                gradient: ClayColors.heroGradient,
                borderRadius: BorderRadius.circular(ClayRadius.lg),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClaySurface(
                    color: ClayColors.royal,
                    shadowColor: ClayColors.royal,
                    radius: ClayRadius.sm,
                    width: 48,
                    height: 48,
                    child: const Center(
                      child: ExcludeSemantics(
                        child: Icon(
                          Icons.sports_esports_rounded,
                          color: ClayColors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: ClaySpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppStrings.menuTitle,
                          style: ClayText.headline.copyWith(color: c.ink),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: ClaySpace.s4),
                        Text(
                          AppStrings.appSubtitle,
                          style: ClayText.caption.copyWith(
                            color: c.secondaryText,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            ClayPressable(
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.wordBank);
              },
              semanticLabel: AppStrings.wordBankSemanticLabel,
              builder: (context, pressed) => ClaySurface(
                color: ClayColors.skyLight,
                gradient: ClayColors.ludoGradient,
                shadowColor: ClayColors.coralDeep,
                radius: ClayRadius.md,
                pressed: pressed,
                padding: const EdgeInsets.all(ClaySpace.s14),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: ClaySphere(
                        diameter: 44,
                        color: ClayColors.coralDeep,
                        icon: Icons.menu_book_rounded,
                        iconColor: ClayColors.white,
                        iconSize: 22,
                        pressed: pressed,
                      ),
                    ),
                    const SizedBox(width: ClaySpace.s12),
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
                            style: ClayText.caption.copyWith(
                              color: c.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: ClaySpace.s8),
                    const ExcludeSemantics(
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: ClayColors.navy,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: ClaySpace.s12),
            ClayPressable(
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, AppRoutes.todBank);
              },
              semanticLabel: TodStrings.todBankMenuSemanticLabel,
              builder: (context, pressed) => ClaySurface(
                color: ClayColors.violetLight,
                gradient: ClayColors.todGradient,
                shadowColor: ClayColors.violetDeep,
                radius: ClayRadius.md,
                pressed: pressed,
                padding: const EdgeInsets.all(ClaySpace.s14),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: ClaySphere(
                        diameter: 44,
                        color: ClayColors.violetDeep,
                        icon: Icons.style_rounded,
                        iconColor: ClayColors.white,
                        iconSize: 22,
                        pressed: pressed,
                      ),
                    ),
                    const SizedBox(width: ClaySpace.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            TodStrings.todBankMenuTitle,
                            style: ClayText.cardTitle.copyWith(color: c.ink),
                          ),
                          const SizedBox(height: ClaySpace.s4),
                          Text(
                            TodStrings.todBankMenuSubtitle,
                            style: ClayText.caption.copyWith(
                              color: c.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: ClaySpace.s8),
                    const ExcludeSemantics(
                      child: Icon(
                        Icons.chevron_right_rounded,
                        color: ClayColors.navy,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
