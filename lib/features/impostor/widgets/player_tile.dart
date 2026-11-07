import 'package:flutter/material.dart';

import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../models/player.dart';
import 'role_badge.dart';

class PlayerTile extends StatelessWidget {
  const PlayerTile({
    super.key,
    required this.player,
    this.showRole = false,
    this.showWord = false,
  });

  final Player player;
  final bool showRole;
  final bool showWord;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final sphereColor =
        ClayColors.players[player.id % ClayColors.players.length];
    final statusText = player.isAlive
        ? ImpostorStrings.statusAlive
        : ImpostorStrings.statusEliminated;
    final wordText = player.word ?? ImpostorStrings.noWordLabel;

    return MergeSemantics(
      child: ClaySurface(
        color: player.isAlive ? c.surface : c.well,
        radius: ClayRadius.md,
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpace.s14,
          vertical: ClaySpace.s12,
        ),
        child: Row(
          children: [
            ExcludeSemantics(
              child: ClaySphere(
                diameter: 40,
                color: player.isAlive ? sphereColor : ClayColors.white,
                icon: player.isAlive
                    ? Icons.person_rounded
                    : Icons.person_off_rounded,
                iconColor: player.isAlive ? null : c.secondaryText,
                iconSize: 20,
              ),
            ),
            const SizedBox(width: ClaySpace.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    player.name,
                    style: ClayText.cardTitleSm.copyWith(
                      color: c.ink,
                      decoration: player.isAlive
                          ? TextDecoration.none
                          : TextDecoration.lineThrough,
                    ),
                  ),
                  const SizedBox(height: ClaySpace.s4),
                  Text(
                    showWord ? '$wordText · $statusText' : statusText,
                    style: ClayText.caption.copyWith(color: c.secondaryText),
                  ),
                ],
              ),
            ),
            if (showRole) ...[
              const SizedBox(width: ClaySpace.s8),
              RoleBadge(role: player.role),
            ],
          ],
        ),
      ),
    );
  }
}
