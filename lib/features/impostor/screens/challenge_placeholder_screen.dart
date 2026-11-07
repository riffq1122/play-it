import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../providers/impostor_game_controller.dart';
import '../providers/word_bank_controller.dart';
import '../widgets/impostor_scaffold.dart';

class ChallengePlaceholderScreen extends StatelessWidget {
  const ChallengePlaceholderScreen({super.key});

  void _playAgainSamePlayers(BuildContext context) {
    final gameController = context.read<ImpostorGameController>();
    final wordBank = context.read<WordBankController>();
    gameController.restartSamePlayers(wordBank.randomPair());
    Navigator.of(context).pushReplacementNamed(AppRoutes.impostorReveal);
  }

  void _resetToSetup(BuildContext context) {
    context.read<ImpostorGameController>().resetToSetup();
    Navigator.of(context).popUntil(
      (route) => route.settings.name == AppRoutes.impostor || route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ImpostorScaffold(
      title: ImpostorStrings.challengeComingSoonTitle,
      onBack: () => _resetToSetup(context),
      children: [
        EntranceAnimation(
          index: 0,
          child: ClaySurface(
            color: ClayColors.lavenderLight,
            gradient: ClayColors.spinWheelGradient,
            shadowColor: ClayColors.lavenderDeep,
            radius: ClayRadius.lg,
            padding: const EdgeInsets.all(ClaySpace.s20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ClaySphere(
                  diameter: 64,
                  color: ClayColors.lavenderDeep,
                  icon: Icons.emoji_events_rounded,
                  iconSize: 30,
                  hasHaloRing: true,
                ),
                const SizedBox(height: ClaySpace.s16),
                Text(
                  ImpostorStrings.challengeComingSoonTitle,
                  style: ClayText.headline.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClaySpace.s8),
                Text(
                  ImpostorStrings.challengeComingSoonMessage,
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
  }
}

