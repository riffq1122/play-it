import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../core/strings/spin_wheel_strings.dart';
import '../../../core/strings/tod_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../spin_wheel/screens/spin_wheel_punishment_screen.dart';
import '../providers/impostor_game_controller.dart';
import '../providers/word_bank_controller.dart';
import '../widgets/impostor_scaffold.dart';

class ChallengeSpinWheelScreen extends StatelessWidget {
  const ChallengeSpinWheelScreen({super.key});

  void _playAgainSamePlayers(BuildContext context) {
    final gameController = context.read<ImpostorGameController>();
    final wordBank = context.read<WordBankController>();
    wordBank.clearCustomWord();
    gameController.restartSamePlayers(wordBank.randomPair());
    Navigator.of(context).pushReplacementNamed(AppRoutes.impostorReveal);
  }

  void _resetToSetup(BuildContext context) {
    context.read<WordBankController>().clearCustomWord();
    context.read<ImpostorGameController>().resetToSetup();
    Navigator.of(context).popUntil(
      (route) => route.settings.name == AppRoutes.impostor || route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ImpostorGameController>();
    final loserNames = controller.state.challengeQueue
        .map((p) => p.name)
        .toList(growable: false);

    return SpinWheelPunishmentScreen(
      loserNames: loserNames,
      subtitle: SpinWheelStrings.punishmentSubtitle,
      onBack: () => _resetToSetup(context),
      completedBuilder: (context) {
        final c = context.clay;

        return ImpostorScaffold(
          title: SpinWheelStrings.title,
          subtitle: SpinWheelStrings.punishmentSubtitle,
          onBack: () => _resetToSetup(context),
          children: [
            EntranceAnimation(
              index: 0,
              child: ClaySurface(
                color: ClayColors.mintLight,
                gradient: ClayColors.barricadeGradient,
                shadowColor: ClayColors.mintDeep,
                radius: ClayRadius.lg,
                padding: const EdgeInsets.all(ClaySpace.s20),
                child: Column(
                  children: [
                    const ClaySphere(
                      diameter: 60,
                      color: ClayColors.mintDeep,
                      icon: Icons.emoji_events_rounded,
                      iconSize: 28,
                      hasHaloRing: true,
                    ),
                    const SizedBox(height: ClaySpace.s14),
                    Text(
                      TodStrings.allChallengesDoneTitle,
                      style: ClayText.headline.copyWith(color: c.ink),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: ClaySpace.s8),
                    Text(
                      TodStrings.allChallengesDoneSubtitle,
                      style: ClayText.caption.copyWith(color: c.ink),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: ClaySpace.s20),
            EntranceAnimation(
              index: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClayButton(
                    label: ImpostorStrings.playAgainSamePlayers,
                    icon: Icons.replay_rounded,
                    onTap: () => _playAgainSamePlayers(context),
                  ),
                  const SizedBox(height: ClaySpace.s12),
                  ClayButton(
                    label: ImpostorStrings.resetSetup,
                    icon: Icons.tune_rounded,
                    variant: ClayButtonVariant.secondary,
                    onTap: () => _resetToSetup(context),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
