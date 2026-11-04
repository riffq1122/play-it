import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../data/challenge_bank.dart';
import '../providers/impostor_game_controller.dart';
import '../providers/word_bank_controller.dart';
import '../widgets/impostor_scaffold.dart';
import '../widgets/spin_wheel.dart';

class ChallengeSpinWheelScreen extends StatefulWidget {
  const ChallengeSpinWheelScreen({super.key});

  @override
  State<ChallengeSpinWheelScreen> createState() =>
      _ChallengeSpinWheelScreenState();
}

class _ChallengeSpinWheelScreenState extends State<ChallengeSpinWheelScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;
  final math.Random _random = math.Random();

  double _startAngle = 0;
  double _targetAngle = 0;
  int? _landedSegmentIndex;
  bool _allCompleted = false;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  void _spinWheel(BuildContext context) {
    if (_spinController.isAnimating) return;

    final segments = ChallengeBank.spinWheelSegments;
    final chosenIndex = _random.nextInt(segments.length);
    final sweep = (2 * math.pi) / segments.length;
    // Rotate so that chosenIndex aligns with the top pointer (angle = 0 mod 2pi)
    final targetAlignment = (segments.length - chosenIndex) * sweep;
    final fullSpins = (4 + _random.nextInt(3)) * 2 * math.pi;

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      setState(() {
        _startAngle = targetAlignment;
        _targetAngle = targetAlignment;
        _landedSegmentIndex = chosenIndex;
      });
      return;
    }

    setState(() {
      _landedSegmentIndex = null;
      _startAngle = _targetAngle % (2 * math.pi);
      _targetAngle = _startAngle + fullSpins + targetAlignment;
    });

    _spinController.forward(from: 0).whenComplete(() {
      if (!mounted) return;
      setState(() => _landedSegmentIndex = chosenIndex);
    });
  }

  void _nextTurnOrFinish(ImpostorGameController controller) {
    final finishedAll = controller.nextChallengeTurn();
    setState(() {
      _landedSegmentIndex = null;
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
      title: ImpostorStrings.spinWheelChallengeTitle,
      subtitle: currentLoser != null && !_allCompleted
          ? ImpostorStrings.challengeTurnProgress(currentTurn, totalLosers)
          : null,
      onBack: () => _resetToSetup(context),
      children: [
        if (!_allCompleted && currentLoser != null) ...[
          EntranceAnimation(
            index: 0,
            child: ClaySurface(
              color: ClayColors.lavenderLight,
              gradient: ClayColors.spinWheelGradient,
              shadowColor: ClayColors.lavenderDeep,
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
                  const SizedBox(height: ClaySpace.s16),
                  AnimatedBuilder(
                    animation: _spinController,
                    builder: (context, _) {
                      final t = Curves.easeOutCubic.transform(
                        _spinController.value,
                      );
                      final angle =
                          _startAngle + ((_targetAngle - _startAngle) * t);
                      return SpinWheelWidget(
                        segments: ChallengeBank.spinWheelSegments,
                        rotationRadians: angle,
                        highlightedIndex: _landedSegmentIndex,
                      );
                    },
                  ),
                  if (_landedSegmentIndex != null) ...[
                    const SizedBox(height: ClaySpace.s16),
                    ClaySurface(
                      color: ClayColors.white,
                      shadowColor: ClayColors.lavenderDeep,
                      radius: ClayRadius.md,
                      width: double.infinity,
                      padding: const EdgeInsets.all(ClaySpace.s16),
                      child: Semantics(
                        liveRegion: true,
                        child: Column(
                          children: [
                            Text(
                              ImpostorStrings.challengeResultHeader,
                              style: ClayText.caption.copyWith(
                                color: c.secondaryText,
                              ),
                            ),
                            const SizedBox(height: ClaySpace.s4),
                            Text(
                              ChallengeBank
                                  .spinWheelSegments[_landedSegmentIndex!],
                              style: ClayText.title.copyWith(color: c.ink),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: ClaySpace.s8),
                            Text(
                              ChallengeBank
                                  .spinWheelDescriptions[_landedSegmentIndex!],
                              style: ClayText.caption.copyWith(color: c.ink),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: ClaySpace.s20),
          EntranceAnimation(
            index: 1,
            child: _landedSegmentIndex == null
                ? ClayButton(
                    label: _spinController.isAnimating
                        ? ImpostorStrings.spinningButton
                        : ImpostorStrings.spinButton,
                    icon: Icons.donut_large_rounded,
                    enabled: !_spinController.isAnimating,
                    onTap: () => _spinWheel(context),
                  )
                : ClayButton(
                    label: state.isLastChallengePlayer
                        ? ImpostorStrings.finishChallengesButton
                        : ImpostorStrings.nextLoserButton,
                    icon: Icons.check_circle_rounded,
                    onTap: () => _nextTurnOrFinish(controller),
                  ),
          ),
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
