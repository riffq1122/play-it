import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../core/strings/ludo_strings.dart';
import '../../../core/strings/spin_wheel_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../../impostor/widgets/challenge_selector.dart';
import '../../impostor/widgets/impostor_scaffold.dart';
import '../../spin_wheel/screens/spin_wheel_punishment_screen.dart';
import '../models/ludo_models.dart';
import '../providers/ludo_controller.dart';
import '../widgets/ludo_color_theme.dart';
import '../widgets/ludo_punishment_screen.dart';
import '../widgets/ludo_token_piece.dart';

class LudoResultScreen extends StatefulWidget {
  const LudoResultScreen({super.key});

  @override
  State<LudoResultScreen> createState() => _LudoResultScreenState();
}

class _LudoResultScreenState extends State<LudoResultScreen> {
  bool _punishmentCompleted = false;

  Future<void> _startPunishment(
    BuildContext context,
    LudoPlayer loserPlayer,
    ChallengeType challengeType,
  ) async {
    final completed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => challengeType == ChallengeType.spinWheel
            ? SpinWheelPunishmentScreen(
                loserNames: [loserPlayer.name],
                subtitle: SpinWheelStrings.ludoPunishmentSubtitle,
              )
            : LudoPunishmentScreen(loserPlayer: loserPlayer),
      ),
    );
    if (!mounted) return;
    if (completed == true) {
      setState(() => _punishmentCompleted = true);
    }
  }

  void _playAgainSamePlayers(BuildContext context, LudoController controller) {
    controller.restartSamePlayers();
    Navigator.of(context).pushReplacementNamed(AppRoutes.ludoPlay);
  }

  void _backToSetup(BuildContext context, LudoController controller) {
    controller.resetToSetup();
    Navigator.of(context).popUntil(
      (route) => route.settings.name == AppRoutes.ludo || route.isFirst,
    );
  }

  void _backToHome(BuildContext context, LudoController controller) {
    controller.resetToSetup();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final controller = context.watch<LudoController>();
    final state = controller.state;

    // Susun peringkat pemain: yang sudah masuk finishOrder lebih dulu,
    // diikuti pemain lain berdasarkan jumlah bidak finish & total kemajuan posisi.
    final rankedPlayers = <LudoPlayer>[];
    for (final finishedId in state.finishOrder) {
      final found = state.players.where((p) => p.id == finishedId);
      if (found.isNotEmpty) {
        rankedPlayers.add(found.first);
      }
    }
    final remainingPlayers = state.players
        .where((p) => !state.finishOrder.contains(p.id))
        .toList()
      ..sort((a, b) {
        final finishDiff =
            state.finishCount(b.id).compareTo(state.finishCount(a.id));
        if (finishDiff != 0) return finishDiff;
        final sumA = state
            .tokensOfPlayer(a.id)
            .fold<int>(0, (sum, t) => sum + t.position);
        final sumB = state
            .tokensOfPlayer(b.id)
            .fold<int>(0, (sum, t) => sum + t.position);
        return sumB.compareTo(sumA);
      });
    rankedPlayers.addAll(remainingPlayers);

    final champion = rankedPlayers.first;
    final lastPlacePlayer = rankedPlayers.last;
    final showPunishment = state.challengesEnabled;

    return ImpostorScaffold(
      title: LudoStrings.resultTitle,
      onBack: () => _backToSetup(context, controller),
      children: [
        // 1. Banner Juara 1
        EntranceAnimation(
          index: 0,
          child: ClaySurface(
            color: champion.color.surfaceLight,
            gradient: champion.color.gradient,
            shadowColor: champion.color.deepAccent,
            radius: ClayRadius.lg,
            padding: const EdgeInsets.all(ClaySpace.s20),
            child: Column(
              children: [
                ClaySphere(
                  diameter: 64,
                  color: champion.color.deepAccent,
                  icon: Icons.emoji_events_rounded,
                  iconSize: 30,
                  hasHaloRing: true,
                ),
                const SizedBox(height: ClaySpace.s16),
                Text(
                  LudoStrings.championTitle(champion.name),
                  style: ClayText.headline.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClaySpace.s8),
                Text(
                  LudoStrings.championBannerSubtitle,
                  style: ClayText.caption.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 2. Daftar Peringkat Semua Pemain
        EntranceAnimation(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(LudoStrings.standingsSectionLabel),
              const SizedBox(height: ClaySpace.s10),
              for (var i = 0; i < rankedPlayers.length; i++) ...[
                if (i > 0) const SizedBox(height: ClaySpace.s10),
                _StandingPlayerCard(
                  rank: i + 1,
                  player: rankedPlayers[i],
                  yardCount: state.yardCount(rankedPlayers[i].id),
                  trackCount: state.trackCount(rankedPlayers[i].id),
                  finishCount: state.finishCount(rankedPlayers[i].id),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 3. Penerima Hukuman (Peringkat Terakhir) jika aktif di Setup
        if (showPunishment) ...[
          EntranceAnimation(
            index: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle(LudoStrings.punishmentSectionTitle),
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
                        LudoStrings.punishmentRecipientLabel(
                          lastPlacePlayer.name,
                        ),
                        style: ClayText.cardTitleSm.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: ClaySpace.s10),
                      ClaySurface(
                        color: ClayColors.white,
                        radius: ClayRadius.pill,
                        padding: const EdgeInsets.symmetric(
                          horizontal: ClaySpace.s12,
                          vertical: ClaySpace.s8,
                        ),
                        child: Text(
                          '${lastPlacePlayer.name} (${LudoStrings.punishmentLastPlaceBadge})',
                          style: ClayText.badge.copyWith(color: c.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: ClaySpace.s20),
        ],

        // 4. Tombol Aksi Akhir (Lanjut ke Tantangan / Main Lagi / Kembali ke Setup / Beranda)
        EntranceAnimation(
          index: showPunishment ? 3 : 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showPunishment && !_punishmentCompleted) ...[
                ClayButton(
                  label: ImpostorStrings.proceedToChallenge,
                  icon: Icons.emoji_events_rounded,
                  onTap: () => _startPunishment(
                    context,
                    lastPlacePlayer,
                    state.challengeType,
                  ),
                ),
                const SizedBox(height: ClaySpace.s12),
              ],
              ClayButton(
                label: LudoStrings.playAgainButton,
                icon: Icons.replay_rounded,
                variant: (!showPunishment || _punishmentCompleted)
                    ? ClayButtonVariant.primary
                    : ClayButtonVariant.secondary,
                onTap: () => _playAgainSamePlayers(context, controller),
              ),
              const SizedBox(height: ClaySpace.s12),
              ClayButton(
                label: LudoStrings.backToSetupButton,
                icon: Icons.tune_rounded,
                variant: ClayButtonVariant.secondary,
                onTap: () => _backToSetup(context, controller),
              ),
              const SizedBox(height: ClaySpace.s12),
              ClayButton(
                label: AppStrings.backToHome,
                icon: Icons.home_rounded,
                variant: ClayButtonVariant.secondary,
                onTap: () => _backToHome(context, controller),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StandingPlayerCard extends StatelessWidget {
  const _StandingPlayerCard({
    required this.rank,
    required this.player,
    required this.yardCount,
    required this.trackCount,
    required this.finishCount,
  });

  final int rank;
  final LudoPlayer player;
  final int yardCount;
  final int trackCount;
  final int finishCount;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final isFirst = rank == 1;

    return ClaySurface(
      color: isFirst ? player.color.surfaceLight : c.surface,
      gradient: isFirst ? player.color.gradient : null,
      shadowColor: isFirst ? player.color.deepAccent : null,
      radius: ClayRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: ClaySpace.s16,
        vertical: ClaySpace.s12,
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: LudoTokenPiece(
              color: player.color,
              size: 38,
            ),
          ),
          const SizedBox(width: ClaySpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${player.name} (${player.color.label})',
                  style: ClayText.cardTitleSm.copyWith(color: c.ink),
                ),
                const SizedBox(height: ClaySpace.s4),
                Text(
                  LudoStrings.tokenSummary(yardCount, trackCount, finishCount),
                  style: ClayText.caption.copyWith(
                    color: isFirst ? c.ink : c.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: ClaySpace.s8),
          ClaySurface(
            color: isFirst ? ClayColors.primary : c.well,
            shadowColor: isFirst ? ClayColors.amberDeep : null,
            radius: ClayRadius.pill,
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s12,
              vertical: ClaySpace.s8,
            ),
            child: Text(
              LudoStrings.rankLabel(rank),
              style: ClayText.badge.copyWith(
                color: isFirst ? ClayColors.navy : c.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
