import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../core/strings/tod_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../tod/models/tod_card.dart';
import '../../tod/providers/tod_bank_controller.dart';
import '../../tod/widgets/tod_deck_picker.dart';
import '../../tod/widgets/tod_flip_card.dart';
import '../providers/impostor_game_controller.dart';
import '../providers/word_bank_controller.dart';
import '../widgets/impostor_scaffold.dart';

class ChallengeTodScreen extends StatefulWidget {
  const ChallengeTodScreen({super.key});

  @override
  State<ChallengeTodScreen> createState() => _ChallengeTodScreenState();
}

class _ChallengeTodScreenState extends State<ChallengeTodScreen> {
  TodPrompt? _drawnPrompt;
  bool _allCompleted = false;

  void _pickDeck(TodType type) {
    final prompt = context.read<TodBankController>().drawPrompt(type);
    setState(() => _drawnPrompt = prompt);
  }

  void _nextTurnOrFinish(ImpostorGameController controller) {
    final hasNext = controller.advanceChallengeTurn();
    setState(() {
      _drawnPrompt = null;
      _allCompleted = !hasNext;
    });
  }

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
    final c = context.clay;
    final controller = context.watch<ImpostorGameController>();
    final state = controller.state;
    final currentLoser = state.currentChallengePlayer;
    final isDone = _allCompleted || currentLoser == null;

    return ImpostorScaffold(
      title: TodStrings.title,
      subtitle: TodStrings.impostorChallengeSubtitle,
      onBack: () => _resetToSetup(context),
      children: [
        if (!isDone) ...[
          EntranceAnimation(
            index: 0,
            child: ClaySurface(
              color: ClayColors.violetLight,
              gradient: ClayColors.todGradient,
              shadowColor: ClayColors.violetDeep,
              radius: ClayRadius.md,
              padding: const EdgeInsets.all(ClaySpace.s16),
              child: Row(
                children: [
                  const ClaySphere(
                    diameter: 44,
                    color: ClayColors.violetDeep,
                    icon: Icons.person_rounded,
                    iconSize: 22,
                  ),
                  const SizedBox(width: ClaySpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ImpostorStrings.turnOf(currentLoser.name),
                          style: ClayText.cardTitle.copyWith(color: c.ink),
                        ),
                        const SizedBox(height: ClaySpace.s4),
                        ClayBadge(
                          text: ImpostorStrings.challengeTurnProgress(
                            state.currentChallengeIndex + 1,
                            state.challengeQueue.length,
                          ),
                          backgroundColor: ClayColors.white,
                          textColor: c.ink,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: ClaySpace.s20),
          if (_drawnPrompt == null)
            EntranceAnimation(
              index: 1,
              child: ClaySurface(
                color: c.surface,
                radius: ClayRadius.lg,
                padding: const EdgeInsets.all(ClaySpace.s20),
                child: TodDeckPicker(onPick: _pickDeck),
              ),
            )
          else ...[
            EntranceAnimation(
              index: 1,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 290),
                  child: TodFlipCard(prompt: _drawnPrompt!),
                ),
              ),
            ),
            const SizedBox(height: ClaySpace.s20),
            EntranceAnimation(
              index: 2,
              child: ClayButton(
                label: state.isLastChallengePlayer
                    ? TodStrings.finishChallengesButton
                    : TodStrings.nextLoserButton,
                icon: Icons.check_circle_rounded,
                onTap: () => _nextTurnOrFinish(controller),
              ),
            ),
          ],
        ] else ...[
          _ChallengesCompletedCard(
            onPlayAgain: () => _playAgainSamePlayers(context),
            onReset: () => _resetToSetup(context),
          ),
        ],
      ],
    );
  }
}


class _ChallengesCompletedCard extends StatelessWidget {
  const _ChallengesCompletedCard({
    required this.onPlayAgain,
    required this.onReset,
  });

  final VoidCallback onPlayAgain;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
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
                onTap: onPlayAgain,
              ),
              const SizedBox(height: ClaySpace.s12),
              ClayButton(
                label: ImpostorStrings.resetSetup,
                icon: Icons.tune_rounded,
                variant: ClayButtonVariant.secondary,
                onTap: onReset,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
