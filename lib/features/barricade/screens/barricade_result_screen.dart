import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/strings/app_strings.dart';
import '../../../core/strings/barricade_strings.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../../impostor/widgets/impostor_scaffold.dart';
import '../models/barricade_models.dart';
import '../providers/barricade_controller.dart';
import '../widgets/barricade_punishment.dart';
import '../widgets/barricade_visuals.dart';
import 'barricade_screen.dart';

class BarricadeResultScreen extends StatefulWidget {
  const BarricadeResultScreen({
    super.key,
    this.controller,
    this.isPunishmentEnabled,
    this.punishmentType,
  });

  final BarricadeController? controller;
  final bool? isPunishmentEnabled;
  final BarricadePunishmentType? punishmentType;

  @override
  State<BarricadeResultScreen> createState() => _BarricadeResultScreenState();
}

class _BarricadeResultScreenState extends State<BarricadeResultScreen> {
  bool _punishmentCompleted = false;

  BarricadeController get _effectiveController =>
      widget.controller ?? BarricadeController.instance;

  Future<void> _startPunishment(
    BuildContext context,
    BarricadePunishmentType type,
    List<BarricadePlayer> losers,
  ) async {
    final completed = await openPunishment(
      context,
      type,
      losers,
    );
    if (!mounted) return;
    if (completed) {
      setState(() => _punishmentCompleted = true);
    }
  }

  void _playAgain(BuildContext context, BarricadeController controller) {
    controller.resetSetupDefaults();
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => BarricadeScreen(controller: controller),
        ),
      );
    }
  }

  void _backToHome(BuildContext context, BarricadeController controller) {
    controller.resetSetupDefaults();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BarricadeController>.value(
      value: _effectiveController,
      child: Consumer<BarricadeController>(
        builder: (context, controller, _) {
          final c = context.clay;
          final winner = controller.winner ??
              (controller.players.isNotEmpty
                  ? controller.players.first
                  : const BarricadePlayer(
                      index: 0,
                      name: 'Player 1',
                      position: GridCoord.center,
                      startPosition: GridCoord(0, 4),
                    ));
          final losers = controller.losingPlayers;
          final punishmentNames = losers.map((p) => p.name).join(', ');
          final isPunishmentEnabled =
              widget.isPunishmentEnabled ?? controller.challengesEnabled;
          final effectivePunishmentType =
              widget.punishmentType ?? controller.punishmentType;

          return ImpostorScaffold(
            title: ImpostorStrings.resultTitle,
            onBack: () => _playAgain(context, controller),
            children: [
              // 1. Winner Hero Banner (Juara 1)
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
                        BarricadeStrings.playerWinsTitle(winner.name),
                        style: ClayText.headline.copyWith(color: c.ink),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: ClaySpace.s8),
                      Text(
                        BarricadeStrings.winnerHeroSubtitle,
                        style: ClayText.caption.copyWith(color: c.ink),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: ClaySpace.s20),

              // 2. Status Semua Pemain
              EntranceAnimation(
                index: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(BarricadeStrings.allPlayersResultLabel),
                    const SizedBox(height: ClaySpace.s10),
                    for (var i = 0; i < controller.players.length; i++) ...[
                      if (i > 0) const SizedBox(height: ClaySpace.s10),
                      _PlayerResultTile(
                        player: controller.players[i],
                        isWinner: controller.players[i].index == winner.index,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: ClaySpace.s20),

              // 3. Daftar Pemain Kalah (Penerima Hukuman)
              if (losers.isNotEmpty) ...[
                EntranceAnimation(
                  index: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(ImpostorStrings.challengeLosersHeader),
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
                              BarricadeStrings.punishmentRecipientsLabel(
                                punishmentNames,
                              ),
                              style:
                                  ClayText.cardTitleSm.copyWith(color: c.ink),
                            ),
                            const SizedBox(height: ClaySpace.s10),
                            Wrap(
                              spacing: ClaySpace.s8,
                              runSpacing: ClaySpace.s8,
                              children: losers.map((loser) {
                                return ClaySurface(
                                  color: ClayColors.white,
                                  radius: ClayRadius.pill,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: ClaySpace.s12,
                                    vertical: ClaySpace.s8,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      BarricadePawnWidget(
                                        playerIndex: loser.index,
                                        size: 16,
                                      ),
                                      const SizedBox(width: ClaySpace.s6),
                                      Text(
                                        loser.name,
                                        style: ClayText.badge
                                            .copyWith(color: c.ink),
                                      ),
                                    ],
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

              // 4. Tombol Aksi Akhir (Mulai Hukuman jika aktif, Main Lagi, & Kembali ke Beranda)
              EntranceAnimation(
                index: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (isPunishmentEnabled &&
                        losers.isNotEmpty &&
                        !_punishmentCompleted) ...[
                      ClayButton(
                        label: BarricadeStrings.startPunishmentButton,
                        icon: Icons.emoji_events_rounded,
                        onTap: () => _startPunishment(
                          context,
                          effectivePunishmentType,
                          losers,
                        ),
                      ),
                      const SizedBox(height: ClaySpace.s12),
                    ],
                    ClayButton(
                      label: BarricadeStrings.playAgainButton,
                      icon: Icons.replay_rounded,
                      variant: (!isPunishmentEnabled || _punishmentCompleted)
                          ? ClayButtonVariant.primary
                          : ClayButtonVariant.secondary,
                      onTap: () => _playAgain(context, controller),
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
        },
      ),
    );
  }
}

class _PlayerResultTile extends StatelessWidget {
  const _PlayerResultTile({
    required this.player,
    required this.isWinner,
  });

  final BarricadePlayer player;
  final bool isWinner;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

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
          BarricadePawnWidget(
            playerIndex: player.index,
            size: 32,
            isActiveTurn: isWinner,
          ),
          const SizedBox(width: ClaySpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  player.name,
                  style: ClayText.cardTitleSm.copyWith(color: c.ink),
                ),
                const SizedBox(height: ClaySpace.s4),
                Text(
                  isWinner
                      ? BarricadeStrings.winnerTileSubtitle
                      : BarricadeStrings.loserTileSubtitle(
                          player.wallsRemaining,
                          BarricadePlayer.maxWalls,
                        ),
                  style: ClayText.caption.copyWith(
                    color: isWinner ? c.ink : c.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: ClaySpace.s8),
          ClaySurface(
            color: isWinner ? ClayColors.primary : ClayColors.coralLight,
            shadowColor:
                isWinner ? ClayColors.amberDeep : ClayColors.coralDeep,
            radius: ClayRadius.pill,
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s12,
              vertical: ClaySpace.s8,
            ),
            child: Text(
              isWinner
                  ? BarricadeStrings.rankFirstBadge
                  : BarricadeStrings.punishmentBadge,
              style: ClayText.badge.copyWith(color: ClayColors.navy),
            ),
          ),
        ],
      ),
    );
  }
}
