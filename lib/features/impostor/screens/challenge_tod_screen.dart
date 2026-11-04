import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../data/challenge_bank.dart';
import '../providers/impostor_game_controller.dart';
import '../providers/word_bank_controller.dart';
import '../widgets/impostor_scaffold.dart';

class ChallengeTodScreen extends StatefulWidget {
  const ChallengeTodScreen({super.key});

  @override
  State<ChallengeTodScreen> createState() => _ChallengeTodScreenState();
}

class _ChallengeTodScreenState extends State<ChallengeTodScreen> {
  final Random _random = Random();
  final Set<int> _usedTruthIndexes = <int>{};
  final Set<int> _usedDareIndexes = <int>{};

  String? _selectedKind;
  String? _drawnPrompt;
  bool _allCompleted = false;

  void _pickCard(bool isTruth) {
    final pool = isTruth ? ChallengeBank.truths : ChallengeBank.dares;
    final used = isTruth ? _usedTruthIndexes : _usedDareIndexes;

    if (used.length >= pool.length) {
      used.clear();
    }

    final available = <int>[
      for (var i = 0; i < pool.length; i++)
        if (!used.contains(i)) i,
    ];
    final chosenIndex = available[_random.nextInt(available.length)];
    used.add(chosenIndex);

    setState(() {
      _selectedKind = isTruth
          ? ImpostorStrings.truthLabel
          : ImpostorStrings.dareLabel;
      _drawnPrompt = pool[chosenIndex];
    });
  }

  void _nextTurnOrFinish(ImpostorGameController controller) {
    final finishedAll = controller.nextChallengeTurn();
    setState(() {
      _selectedKind = null;
      _drawnPrompt = null;
      _allCompleted = finishedAll;
    });
  }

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
    final controller = context.watch<ImpostorGameController>();
    final state = controller.state;
    final currentLoser = state.currentChallengePlayer;
    final totalLosers = state.challengeQueue.length;
    final currentTurn = state.currentChallengeIndex + 1;

    return ImpostorScaffold(
      title: ImpostorStrings.todChallengeTitle,
      subtitle: currentLoser != null && !_allCompleted
          ? ImpostorStrings.challengeTurnProgress(currentTurn, totalLosers)
          : null,
      onBack: () => _resetToSetup(context),
      children: [
        if (!_allCompleted && currentLoser != null) ...[
          EntranceAnimation(
            index: 0,
            child: ClaySurface(
              color: ClayColors.violetLight,
              gradient: ClayColors.todGradient,
              shadowColor: ClayColors.violetDeep,
              radius: ClayRadius.lg,
              padding: const EdgeInsets.all(ClaySpace.s20),
              child: Column(
                children: [
                  ClayBadge(
                    text: ImpostorStrings.challengeTurnProgress(
                      currentTurn,
                      totalLosers,
                    ),
                    backgroundColor: ClayColors.white,
                    textColor: ClayColors.navy,
                  ),
                  const SizedBox(height: ClaySpace.s12),
                  Text(
                    ImpostorStrings.turnOf(currentLoser.name),
                    style: ClayText.headline.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s8),
                  Text(
                    ImpostorStrings.chooseTruthOrDarePrompt,
                    style: ClayText.caption.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s16),
                  if (_drawnPrompt == null)
                    Row(
                      children: [
                        Expanded(
                          child: _TodOptionCard(
                            title: ImpostorStrings.truthLabel,
                            subtitle: ImpostorStrings.truthSubtitle,
                            icon: Icons.psychology_rounded,
                            gradient: ClayColors.ludoGradient,
                            accent: ClayColors.skyDeep,
                            onTap: () => _pickCard(true),
                          ),
                        ),
                        const SizedBox(width: ClaySpace.s14),
                        Expanded(
                          child: _TodOptionCard(
                            title: ImpostorStrings.dareLabel,
                            subtitle: ImpostorStrings.dareSubtitle,
                            icon: Icons.bolt_rounded,
                            gradient: ClayColors.impostorGradient,
                            accent: ClayColors.coralDeep,
                            onTap: () => _pickCard(false),
                          ),
                        ),
                      ],
                    )
                  else
                    ClaySurface(
                      color: ClayColors.white,
                      shadowColor: ClayColors.violetDeep,
                      radius: ClayRadius.md,
                      width: double.infinity,
                      padding: const EdgeInsets.all(ClaySpace.s16),
                      child: Semantics(
                        liveRegion: true,
                        child: Column(
                          children: [
                            ClayBadge(
                              text: _selectedKind ?? '',
                              backgroundColor: ClayColors.violetLight,
                              textColor: c.ink,
                            ),
                            const SizedBox(height: ClaySpace.s12),
                            Text(
                              _drawnPrompt!,
                              style: ClayText.title.copyWith(color: c.ink),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (_drawnPrompt != null) ...[
            const SizedBox(height: ClaySpace.s20),
            EntranceAnimation(
              index: 1,
              child: ClayButton(
                label: state.isLastChallengePlayer
                    ? ImpostorStrings.finishChallengesButton
                    : ImpostorStrings.nextLoserButton,
                icon: Icons.check_circle_rounded,
                onTap: () => _nextTurnOrFinish(controller),
              ),
            ),
          ],
        ] else ...[
          EntranceAnimation(
            index: 0,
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
      ],
    );
  }
}

class _TodOptionCard extends StatelessWidget {
  const _TodOptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final LinearGradient gradient;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClayPressable(
      onTap: onTap,
      semanticLabel: '$title, $subtitle',
      builder: (context, pressed) => ClaySurface(
        color: accent,
        gradient: gradient,
        shadowColor: accent,
        radius: ClayRadius.md,
        pressed: pressed,
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpace.s14,
          vertical: ClaySpace.s20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClaySphere(
              diameter: 48,
              color: accent,
              icon: icon,
              iconSize: 24,
              pressed: pressed,
            ),
            const SizedBox(height: ClaySpace.s12),
            Text(
              title,
              style: ClayText.cardTitle.copyWith(color: c.ink),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: ClaySpace.s4),
            Text(
              subtitle,
              style: ClayText.caption.copyWith(color: c.ink),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
