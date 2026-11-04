import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../providers/impostor_game_controller.dart';
import '../providers/word_bank_controller.dart';
import '../widgets/challenge_selector.dart';
import '../widgets/impostor_scaffold.dart';
import '../widgets/player_count_stepper.dart';
import '../widgets/player_name_field.dart';

class ImpostorSetupScreen extends StatelessWidget {
  const ImpostorSetupScreen({super.key});

  void _startGame(BuildContext context) {
    final gameController = context.read<ImpostorGameController>();
    if (!gameController.canStartGame) return;

    final wordBank = context.read<WordBankController>();
    final pair = wordBank.randomPair();
    gameController.startGame(pair);
    Navigator.of(context).pushNamed(AppRoutes.impostorReveal);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final controller = context.watch<ImpostorGameController>();
    final activeNames = controller.activePlayerNames;
    final duplicates = controller.duplicateNameIndexes;

    return ImpostorScaffold(
      title: ImpostorStrings.title,
      subtitle: ImpostorStrings.setupSubtitle,
      trailingAction: ClayPressable(
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.wordBank),
        semanticLabel: ImpostorStrings.wordBankTooltip,
        builder: (context, pressed) => ClaySurface(
          color: ClayColors.white,
          shadowColor: ClayColors.coralDeep,
          radius: ClayRadius.sm,
          pressed: pressed,
          width: ClaySize.minTouch,
          height: ClaySize.minTouch,
          child: Center(
            child: ExcludeSemantics(
              child: Icon(
                Icons.menu_book_rounded,
                size: 22,
                color: c.ink,
              ),
            ),
          ),
        ),
      ),
      children: [
        EntranceAnimation(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(ImpostorStrings.playerCountLabel),
              const SizedBox(height: ClaySpace.s10),
              PlayerCountStepper(
                count: controller.playerCount,
                onChanged: controller.setPlayerCount,
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        EntranceAnimation(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(ImpostorStrings.playerNamesLabel),
              const SizedBox(height: ClaySpace.s10),
              for (var i = 0; i < activeNames.length; i++) ...[
                if (i > 0) const SizedBox(height: ClaySpace.s10),
                PlayerNameField(
                  index: i,
                  value: activeNames[i],
                  hasDuplicateError: duplicates.contains(i),
                  onChanged: (value) => controller.updatePlayerName(i, value),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        EntranceAnimation(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(ImpostorStrings.challengeSectionTitle),
              const SizedBox(height: ClaySpace.s10),
              ChallengeSelector(
                enabled: controller.challengesEnabled,
                selectedType: controller.challengeType,
                onEnabledChanged: controller.setChallengesEnabled,
                onTypeChanged: controller.setChallengeType,
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        EntranceAnimation(
          index: 3,
          child: ClayButton(
            label: ImpostorStrings.startGame,
            icon: Icons.play_arrow_rounded,
            enabled: controller.canStartGame,
            onTap: () => _startGame(context),
          ),
        ),
      ],
    );
  }
}
