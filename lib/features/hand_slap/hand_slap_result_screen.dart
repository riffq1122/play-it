import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/strings/app_strings.dart';
import '../../core/strings/hand_slap_strings.dart';
import '../../core/strings/impostor_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_button.dart';
import '../../widgets/clay/clay_sphere.dart';
import '../../widgets/clay/clay_surface.dart';
import '../../widgets/clay/entrance_animation.dart';
import '../home/section_heading.dart';
import '../impostor/widgets/impostor_scaffold.dart';
import 'controllers/hand_slap_controller.dart';
import 'hand_slap_punishment.dart';
import 'hand_slap_screen.dart';

class HandSlapResultScreen extends StatefulWidget {
  const HandSlapResultScreen({
    super.key,
    this.isPunishmentActive,
    this.punishmentType,
  });

  final bool? isPunishmentActive;
  final PunishmentType? punishmentType;

  @override
  State<HandSlapResultScreen> createState() => _HandSlapResultScreenState();
}

class _HandSlapResultScreenState extends State<HandSlapResultScreen> {
  bool _punishmentCompleted = false;

  Future<void> _startPunishment(
    BuildContext context,
    PunishmentType type,
    List<int> lowestPlayerIndexes,
  ) async {
    final completed = await openPunishment(
      context,
      type,
      lowestPlayerIndexes,
    );
    if (!mounted) return;
    if (completed) {
      setState(() => _punishmentCompleted = true);
    }
  }

  void _playAgain(BuildContext context) {
    context.read<HandSlapController>().resetToSetup();
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const HandSlapScreen()),
      );
    }
  }

  void _backToHome(BuildContext context) {
    context.read<HandSlapController>().resetToSetup();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final controller = context.watch<HandSlapController>();
    final playerCount = controller.playerMode;
    final winnerIndex = controller.winnerIndex ?? 0;
    final winnerNumber = winnerIndex + 1;
    final isPunishmentActive =
        widget.isPunishmentActive ?? controller.isPunishmentActive;
    final effectivePunishmentType =
        widget.punishmentType ?? controller.punishmentType;

    // Daftar index pemain dengan skor terendah (termasuk seri di posisi terendah).
    final List<int> lowestPlayerIndexes = controller.lowestScoringPlayers;
    final punishmentNames = lowestPlayerIndexes
        .map((index) => HandSlapStrings.playerFullName(index + 1))
        .join(', ');

    return ImpostorScaffold(
      title: ImpostorStrings.resultTitle,
      onBack: () => _playAgain(context),
      children: [
        // 1. Winner Hero Banner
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
                  diameter: 64,
                  color: ClayColors.mintDeep,
                  icon: Icons.emoji_events_rounded,
                  iconSize: 30,
                  hasHaloRing: true,
                ),
                const SizedBox(height: ClaySpace.s16),
                Text(
                  HandSlapStrings.winnerTitle(winnerNumber),
                  style: ClayText.headline.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClaySpace.s8),
                Text(
                  HandSlapStrings.winnerSubtitle(controller.targetScore),
                  style: ClayText.caption.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 2. Skor Semua Pemain (sesuai mode 2 / 3 / 4 pemain)
        EntranceAnimation(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionLabel(HandSlapStrings.allPlayersScoreLabel),
              const SizedBox(height: ClaySpace.s10),
              for (var i = 0; i < playerCount; i++) ...[
                if (i > 0) const SizedBox(height: ClaySpace.s10),
                _PlayerScoreTile(
                  playerIndex: i,
                  score: controller.scoreOf(i),
                  targetScore: controller.targetScore,
                  isWinner: i == winnerIndex,
                  isLowest: lowestPlayerIndexes.contains(i),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 3. Penerima Hukuman (Skor Terendah)
        if (isPunishmentActive) ...[
          EntranceAnimation(
            index: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(HandSlapStrings.punishmentTitle),
                const SizedBox(height: ClaySpace.s10),
                ClaySurface(
                  color: ClayColors.lavenderLight,
                  gradient: ClayColors.spinWheelGradient,
                  shadowColor: ClayColors.lavenderDeep,
                  radius: ClayRadius.md,
                  padding: const EdgeInsets.all(ClaySpace.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        HandSlapStrings.punishmentRecipientsLabel(
                          punishmentNames,
                        ),
                        style: ClayText.cardTitleSm.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: ClaySpace.s10),
                      Wrap(
                        spacing: ClaySpace.s8,
                        runSpacing: ClaySpace.s8,
                        children: lowestPlayerIndexes.map((index) {
                          return ClaySurface(
                            color: ClayColors.white,
                            radius: ClayRadius.pill,
                            padding: const EdgeInsets.symmetric(
                              horizontal: ClaySpace.s12,
                              vertical: ClaySpace.s8,
                            ),
                            child: Text(
                              HandSlapStrings.playerScoreChip(
                                index + 1,
                                controller.scoreOf(index),
                              ),
                              style: ClayText.badge.copyWith(color: c.ink),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: ClaySpace.s20),
        ],

        // 4. Tombol Aksi Akhir
        EntranceAnimation(
          index: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (isPunishmentActive && !_punishmentCompleted) ...[
                ClayButton(
                  label: ImpostorStrings.proceedToChallenge,
                  icon: Icons.emoji_events_rounded,
                  onTap: () => _startPunishment(
                    context,
                    effectivePunishmentType,
                    lowestPlayerIndexes,
                  ),
                ),
                const SizedBox(height: ClaySpace.s12),
              ],
              ClayButton(
                label: HandSlapStrings.playAgain,
                icon: Icons.replay_rounded,
                variant: (!isPunishmentActive || _punishmentCompleted)
                    ? ClayButtonVariant.primary
                    : ClayButtonVariant.secondary,
                onTap: () => _playAgain(context),
              ),
              const SizedBox(height: ClaySpace.s12),
              ClayButton(
                label: AppStrings.backToHome,
                icon: Icons.home_rounded,
                variant: ClayButtonVariant.secondary,
                onTap: () => _backToHome(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlayerScoreTile extends StatelessWidget {
  const _PlayerScoreTile({
    required this.playerIndex,
    required this.score,
    required this.targetScore,
    required this.isWinner,
    required this.isLowest,
  });

  final int playerIndex;
  final int score;
  final int targetScore;
  final bool isWinner;
  final bool isLowest;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final playerNumber = playerIndex + 1;
    final playerColor =
        ClayColors.players[playerIndex % ClayColors.players.length];

    final String statusText;
    if (isWinner) {
      statusText = HandSlapStrings.statusWinner;
    } else if (isLowest) {
      statusText = HandSlapStrings.statusLowestScore;
    } else {
      statusText = HandSlapStrings.statusParticipant;
    }

    return ClaySurface(
      color: isWinner ? ClayColors.mintLight : c.surface,
      gradient: isWinner ? ClayColors.barricadeGradient : null,
      shadowColor: isWinner ? ClayColors.mintDeep : null,
      radius: ClayRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: ClaySpace.s16,
        vertical: ClaySpace.s12,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: playerColor,
              shape: BoxShape.circle,
            ),
            child: Text(
              HandSlapStrings.playerLabel(playerNumber),
              style: ClayText.badge.copyWith(
                color: playerColor == ClayColors.primary
                    ? ClayColors.navy
                    : ClayColors.white,
              ),
            ),
          ),
          const SizedBox(width: ClaySpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  HandSlapStrings.playerFullName(playerNumber),
                  style: ClayText.cardTitleSm.copyWith(color: c.ink),
                ),
                const SizedBox(height: ClaySpace.s4),
                Text(
                  statusText,
                  style: ClayText.caption.copyWith(
                    color: isWinner ? c.ink : c.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: ClaySpace.s8),
          ClaySurface(
            color: isWinner ? ClayColors.primary : c.well,
            shadowColor: isWinner ? ClayColors.amberDeep : null,
            radius: ClayRadius.pill,
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s12,
              vertical: ClaySpace.s8,
            ),
            child: Text(
              HandSlapStrings.scoreProgressBadge(score, targetScore),
              style: ClayText.badge.copyWith(
                color: isWinner ? ClayColors.navy : c.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
