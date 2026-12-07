import 'package:flutter/material.dart';

import '../../../core/strings/ludo_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../../impostor/widgets/impostor_scaffold.dart';
import '../models/ludo_models.dart';

/// Layar sementara setelah tombol Mulai Game ditekan sebelum papan Ludo dibangun.
/// Menampilkan ringkasan pemain & status tantangan yang dikonfigurasi di Setup.
class LudoGamePlaceholderScreen extends StatelessWidget {
  const LudoGamePlaceholderScreen({super.key, required this.config});

  final LudoGameConfig config;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final challengeStatusText = config.challengesEnabled
        ? '${LudoStrings.challengeOnPrefix}: ${config.challengeType.label}'
        : LudoStrings.challengeOffLabel;

    return ImpostorScaffold(
      title: LudoStrings.title,
      subtitle: LudoStrings.gameReadyBadge,
      children: [
        EntranceAnimation(
          index: 0,
          child: ClaySurface(
            color: ClayColors.skyLight,
            gradient: ClayColors.ludoGradient,
            shadowColor: ClayColors.skyDeep,
            radius: ClayRadius.lg,
            padding: const EdgeInsets.all(ClaySpace.s20),
            child: Column(
              children: [
                const ExcludeSemantics(
                  child: ClaySphere(
                    diameter: 60,
                    color: ClayColors.skyDeep,
                    icon: Icons.casino_rounded,
                    iconColor: ClayColors.white,
                    iconSize: 30,
                    hasHaloRing: true,
                  ),
                ),
                const SizedBox(height: ClaySpace.s14),
                Text(
                  LudoStrings.gamePlaceholderTitle,
                  style: ClayText.title.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClaySpace.s6),
                Text(
                  LudoStrings.gamePlaceholderSubtitle,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(LudoStrings.playersSummaryLabel),
              const SizedBox(height: ClaySpace.s10),
              for (var i = 0; i < config.players.length; i++) ...[
                if (i > 0) const SizedBox(height: ClaySpace.s10),
                _PlayerSummaryTile(player: config.players[i]),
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
              const SectionLabel(LudoStrings.challengeSummaryLabel),
              const SizedBox(height: ClaySpace.s10),
              ClaySurface(
                color: c.surface,
                radius: ClayRadius.md,
                padding: const EdgeInsets.symmetric(
                  horizontal: ClaySpace.s16,
                  vertical: ClaySpace.s14,
                ),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: ClaySphere(
                        diameter: 40,
                        color: config.challengesEnabled
                            ? ClayColors.lavenderDeep
                            : c.well,
                        icon: Icons.emoji_events_rounded,
                        iconColor: config.challengesEnabled
                            ? ClayColors.white
                            : c.secondaryText,
                        iconSize: 20,
                      ),
                    ),
                    const SizedBox(width: ClaySpace.s12),
                    Expanded(
                      child: Text(
                        challengeStatusText,
                        style: ClayText.cardTitleSm.copyWith(color: c.ink),
                      ),
                    ),
                    ClayBadge(
                      text: config.challengesEnabled
                          ? LudoStrings.challengeOnPrefix
                          : LudoStrings.challengeOffLabel,
                      backgroundColor: config.challengesEnabled
                          ? ClayColors.lavenderLight
                          : c.well,
                      textColor: ClayColors.navy,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        EntranceAnimation(
          index: 3,
          child: ClayButton(
            label: LudoStrings.backToSetupButton,
            icon: Icons.arrow_back_rounded,
            variant: ClayButtonVariant.secondary,
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}

class _PlayerSummaryTile extends StatelessWidget {
  const _PlayerSummaryTile({required this.player});

  final LudoPlayerConfig player;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final iconColor = player.color == LudoPlayerColor.yellow
        ? ClayColors.navy
        : ClayColors.white;

    return ClaySurface(
      color: c.surface,
      radius: ClayRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: ClaySpace.s14,
        vertical: ClaySpace.s12,
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: ClaySphere(
              diameter: 36,
              color: player.color.color,
              icon: Icons.person_rounded,
              iconColor: iconColor,
              iconSize: 18,
            ),
          ),
          const SizedBox(width: ClaySpace.s12),
          Expanded(
            child: Text(
              player.name,
              style: ClayText.cardTitleSm.copyWith(color: c.ink),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: ClaySpace.s8),
          ClayBadge(
            text: player.color.label,
            backgroundColor: player.color.softColor,
            textColor: ClayColors.navy,
          ),
        ],
      ),
    );
  }
}
