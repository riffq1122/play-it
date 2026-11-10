import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../models/player.dart';
import '../providers/impostor_game_controller.dart';
import '../widgets/impostor_scaffold.dart';

class VotingScreen extends StatefulWidget {
  const VotingScreen({super.key});

  @override
  State<VotingScreen> createState() => _VotingScreenState();
}

class _VotingScreenState extends State<VotingScreen> {
  int? _selectedPlayerId;

  Future<void> _confirmAndEliminate(
    BuildContext context,
    Player suspect,
  ) async {
    final c = context.clay;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: ClaySurface(
              color: c.surface,
              shadowColor: ClayColors.coralDeep,
              radius: ClayRadius.lg,
              padding: const EdgeInsets.all(ClaySpace.s20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    ImpostorStrings.confirmEliminateTitle,
                    style: ClayText.title.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s10),
                  Text(
                    ImpostorStrings.confirmEliminateMessage(suspect.name),
                    style: ClayText.caption.copyWith(color: c.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s20),
                  Row(
                    children: [
                      Expanded(
                        child: ClayPressable(
                          onTap: () => Navigator.of(dialogContext).pop(false),
                          semanticLabel: ImpostorStrings.cancel,
                          builder: (context, pressed) => ClaySurface(
                            color: c.well,
                            radius: ClayRadius.md,
                            pressed: pressed,
                            padding: const EdgeInsets.symmetric(
                              vertical: ClaySpace.s12,
                            ),
                            child: Center(
                              child: Text(
                                ImpostorStrings.cancel,
                                style: ClayText.button.copyWith(color: c.ink),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: ClaySpace.s12),
                      Expanded(
                        child: ClayPressable(
                          onTap: () => Navigator.of(dialogContext).pop(true),
                          semanticLabel: ImpostorStrings.confirmEliminateButton,
                          builder: (context, pressed) => ClaySurface(
                            color: ClayColors.primary,
                            shadowColor: ClayColors.amberDeep,
                            radius: ClayRadius.md,
                            pressed: pressed,
                            padding: const EdgeInsets.symmetric(
                              vertical: ClaySpace.s12,
                            ),
                            child: Center(
                              child: Text(
                                ImpostorStrings.confirmEliminateButton,
                                style: ClayText.button.copyWith(
                                  color: ClayColors.navy,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (confirmed != true || !context.mounted) return;
    context.read<ImpostorGameController>().eliminatePlayer(suspect.id);
    Navigator.of(context).pushReplacementNamed(AppRoutes.impostorElimination);
  }

  Future<void> _confirmAndSkipVote(BuildContext context) async {
    final c = context.clay;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: ClaySurface(
              color: c.surface,
              shadowColor: ClayColors.skyDeep,
              radius: ClayRadius.lg,
              padding: const EdgeInsets.all(ClaySpace.s20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    ImpostorStrings.confirmSkipVoteTitle,
                    style: ClayText.title.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s10),
                  Text(
                    ImpostorStrings.confirmSkipVoteMessage,
                    style: ClayText.caption.copyWith(color: c.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s20),
                  Row(
                    children: [
                      Expanded(
                        child: ClayPressable(
                          onTap: () => Navigator.of(dialogContext).pop(false),
                          semanticLabel: ImpostorStrings.cancel,
                          builder: (context, pressed) => ClaySurface(
                            color: c.well,
                            radius: ClayRadius.md,
                            pressed: pressed,
                            padding: const EdgeInsets.symmetric(
                              vertical: ClaySpace.s12,
                            ),
                            child: Center(
                              child: Text(
                                ImpostorStrings.cancel,
                                style: ClayText.button.copyWith(color: c.ink),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: ClaySpace.s12),
                      Expanded(
                        child: ClayPressable(
                          onTap: () => Navigator.of(dialogContext).pop(true),
                          semanticLabel: ImpostorStrings.confirmSkipVoteButton,
                          builder: (context, pressed) => ClaySurface(
                            color: ClayColors.primary,
                            shadowColor: ClayColors.amberDeep,
                            radius: ClayRadius.md,
                            pressed: pressed,
                            padding: const EdgeInsets.symmetric(
                              vertical: ClaySpace.s12,
                            ),
                            child: Center(
                              child: Text(
                                ImpostorStrings.confirmSkipVoteButton,
                                style: ClayText.button.copyWith(
                                  color: ClayColors.navy,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (confirmed != true || !context.mounted) return;
    context.read<ImpostorGameController>().skipVote();
    Navigator.of(context).pushReplacementNamed(AppRoutes.impostorPlay);
  }

  @override
  Widget build(BuildContext context) {
    final alivePlayers =
        context.watch<ImpostorGameController>().state.alivePlayers;

    Player? selectedPlayer;
    for (final p in alivePlayers) {
      if (p.id == _selectedPlayerId) {
        selectedPlayer = p;
        break;
      }
    }

    return ImpostorScaffold(
      title: ImpostorStrings.votingTitle,
      subtitle: ImpostorStrings.votingSubtitle,
      confirmExitOnBack: true,
      children: [
        EntranceAnimation(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(ImpostorStrings.selectPlayerPrompt),
              const SizedBox(height: ClaySpace.s10),
              for (var i = 0; i < alivePlayers.length; i++) ...[
                if (i > 0) const SizedBox(height: ClaySpace.s10),
                _SuspectOptionCard(
                  player: alivePlayers[i],
                  selected: alivePlayers[i].id == _selectedPlayerId,
                  onTap: () => setState(
                    () => _selectedPlayerId = alivePlayers[i].id,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        EntranceAnimation(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClayButton(
                label: selectedPlayer != null
                    ? ImpostorStrings.eliminatePlayerButton(selectedPlayer.name)
                    : ImpostorStrings.selectPlayerPrompt,
                icon: Icons.gavel_rounded,
                enabled: selectedPlayer != null,
                onTap: selectedPlayer != null
                    ? () => _confirmAndEliminate(context, selectedPlayer!)
                    : null,
              ),
              const SizedBox(height: ClaySpace.s12),
              ClayButton(
                label: ImpostorStrings.skipVoteButton,
                icon: Icons.skip_next_rounded,
                variant: ClayButtonVariant.secondary,
                onTap: () => _confirmAndSkipVote(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SuspectOptionCard extends StatelessWidget {
  const _SuspectOptionCard({
    required this.player,
    required this.selected,
    required this.onTap,
  });

  final Player player;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final sphereColor =
        ClayColors.players[player.id % ClayColors.players.length];

    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: ClayPressable(
        onTap: onTap,
        semanticLabel: ImpostorStrings.selectSuspectSemanticLabel(
          player.name,
          selected,
        ),
        builder: (context, pressed) {
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ClayRadius.md),
              border: Border.all(
                color: selected ? ClayColors.navy : Colors.transparent,
                width: ClaySize.border,
              ),
            ),
            child: ClaySurface(
              color: selected ? ClayColors.coralLight : c.surface,
              gradient: selected ? ClayColors.impostorGradient : null,
              shadowColor: selected ? ClayColors.coralDeep : null,
              radius: ClayRadius.md,
              pressed: pressed,
              padding: const EdgeInsets.symmetric(
                horizontal: ClaySpace.s16,
                vertical: ClaySpace.s12,
              ),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: ClaySphere(
                      diameter: 40,
                      color: sphereColor,
                      icon: Icons.person_rounded,
                      iconSize: 20,
                      pressed: pressed,
                    ),
                  ),
                  const SizedBox(width: ClaySpace.s12),
                  Expanded(
                    child: Text(
                      player.name,
                      style: ClayText.cardTitle.copyWith(color: c.ink),
                    ),
                  ),
                  const SizedBox(width: ClaySpace.s8),
                  ExcludeSemantics(
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: selected ? ClayColors.navy : c.well,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        selected
                            ? Icons.check_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color: selected ? ClayColors.white : c.secondaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
