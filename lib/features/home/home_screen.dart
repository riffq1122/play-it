import 'package:flutter/material.dart';

import '../../core/strings/app_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/entrance_animation.dart';
import 'challenge_card.dart';
import 'featured_game_card.dart';
import 'game_card.dart';
import 'home_header.dart';
import 'section_heading.dart';
import 'word_bank_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Center(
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

                  const SizedBox(height: ClaySpace.s20),

                  // 5. Section: Bank kata (Index 4)
                  EntranceAnimation(
                    index: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        SectionTitle(AppStrings.wordBankSection),
                        SizedBox(height: ClaySpace.s10),
                        WordBankCard(),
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
