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
import '../../home/section_heading.dart';
import '../models/role.dart';
import '../providers/impostor_game_controller.dart';
import '../providers/word_bank_controller.dart';
import '../widgets/impostor_scaffold.dart';
import '../widgets/player_tile.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  void _proceedToChallenge(
    BuildContext context,
    ImpostorGameController controller,
  ) {
    controller.startChallenges();
    final route =
        controller.state.settings.challengeType == ChallengeType.spinWheel
            ? AppRoutes.impostorSpinWheel
            : AppRoutes.impostorTod;
    Navigator.of(context).pushReplacementNamed(route);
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
    final civilianWon = state.winner == Winner.civilian;
    final challengesActive =
        state.settings.challengesEnabled && state.challengeQueue.isNotEmpty;

    return ImpostorScaffold(
      title: ImpostorStrings.resultTitle,
      onBack: () => _resetToSetup(context),
      children: [
        // 1. Winner Hero Banner
        EntranceAnimation(
          index: 0,
          child: ClaySurface(
            color: civilianWon ? ClayColors.mintLight : ClayColors.coralLight,
            gradient: civilianWon
                ? ClayColors.barricadeGradient
                : ClayColors.impostorGradient,
            shadowColor: civilianWon
                ? ClayColors.mintDeep
                : ClayColors.coralDeep,
            radius: ClayRadius.lg,
            padding: const EdgeInsets.all(ClaySpace.s20),
            child: Column(
              children: [
                ClaySphere(
                  diameter: 64,
                  color: civilianWon
                      ? ClayColors.mintDeep
                      : ClayColors.coralDeep,
                  icon: civilianWon
                      ? Icons.emoji_events_rounded
                      : Icons.person_search_rounded,
                  iconSize: 30,
                  hasHaloRing: true,
                ),
                const SizedBox(height: ClaySpace.s16),
                Text(
                  civilianWon
                      ? ImpostorStrings.civilianWinsTitle
                      : ImpostorStrings.impostorWinsTitle,
                  style: ClayText.headline.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClaySpace.s8),
                Text(
                  civilianWon
                      ? ImpostorStrings.civilianWinsSubtitle
                      : ImpostorStrings.impostorWinsSubtitle,
                  style: ClayText.caption.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 2. Kedua Kata Rahasia
        EntranceAnimation(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(ImpostorStrings.secretWordsSection),
              const SizedBox(height: ClaySpace.s10),
              Row(
                children: [
                  Expanded(
                    child: _WordRevealCard(
                      label: ImpostorStrings.civilianWordLabel,
                      word: state.civilianWord,
                      gradient: ClayColors.barricadeGradient,
                      accent: ClayColors.mintDeep,
                    ),
                  ),
                  const SizedBox(width: ClaySpace.s14),
                  Expanded(
                    child: _WordRevealCard(
                      label: ImpostorStrings.impostorWordLabel,
                      word: state.impostorWord,
                      gradient: ClayColors.impostorGradient,
                      accent: ClayColors.coralDeep,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 3. Peran Semua Pemain
        EntranceAnimation(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(ImpostorStrings.allPlayersRoleSection),
              const SizedBox(height: ClaySpace.s10),
              for (var i = 0; i < state.players.length; i++) ...[
                if (i > 0) const SizedBox(height: ClaySpace.s10),
                PlayerTile(
                  player: state.players[i],
                  showRole: true,
                  showWord: true,
                ),
              ],
            ],
          ),
        ),

        // 4. Daftar pemain kalah yang kena tantangan (jika aktif)
        if (challengesActive) ...[
          const SizedBox(height: ClaySpace.s20),
          EntranceAnimation(
            index: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle(ImpostorStrings.challengeLosersHeader),
                const SizedBox(height: ClaySpace.s10),
                ClaySurface(
                  color: ClayColors.lavenderLight,
                  gradient: ClayColors.spinWheelGradient,
                  shadowColor: ClayColors.lavenderDeep,
                  radius: ClayRadius.md,
                  padding: const EdgeInsets.all(ClaySpace.s16),
                  child: Wrap(
                    spacing: ClaySpace.s8,
                    runSpacing: ClaySpace.s8,
                    children: state.challengeQueue.map((loser) {
                      return ClaySurface(
                        color: ClayColors.white,
                        radius: ClayRadius.pill,
                        padding: const EdgeInsets.symmetric(
                          horizontal: ClaySpace.s12,
                          vertical: ClaySpace.s8,
                        ),
                        child: Text(
                          loser.name,
                          style: ClayText.badge.copyWith(color: c.ink),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: ClaySpace.s20),

        // 5. Tombol aksi akhir
        EntranceAnimation(
          index: 4,
          child: challengesActive
              ? ClayButton(
                  label: ImpostorStrings.proceedToChallenge,
                  icon: Icons.emoji_events_rounded,
                  onTap: () => _proceedToChallenge(context, controller),
                )
              : Column(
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

class _WordRevealCard extends StatelessWidget {
  const _WordRevealCard({
    required this.label,
    required this.word,
    required this.gradient,
    required this.accent,
  });

  final String label;
  final String word;
  final LinearGradient gradient;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClaySurface(
      color: accent,
      gradient: gradient,
      shadowColor: accent,
      radius: ClayRadius.md,
      padding: const EdgeInsets.all(ClaySpace.s14),
      child: Column(
        children: [
          Text(
            label,
            style: ClayText.caption.copyWith(color: c.ink),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: ClaySpace.s8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s10,
              vertical: ClaySpace.s8,
            ),
            decoration: BoxDecoration(
              color: ClayColors.white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(ClayRadius.sm),
            ),
            child: Text(
              word,
              style: ClayText.cardTitle.copyWith(color: c.ink),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
