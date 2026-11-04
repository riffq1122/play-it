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
import '../models/role.dart';
import '../providers/impostor_game_controller.dart';
import '../widgets/impostor_scaffold.dart';
import '../widgets/role_badge.dart';

class EliminationScreen extends StatelessWidget {
  const EliminationScreen({super.key});

  void _continueNext(BuildContext context) {
    final controller = context.read<ImpostorGameController>();
    final hasWinner = controller.continueAfterElimination();
    if (hasWinner) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.impostorResult);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.impostorDiscussion);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final state = context.watch<ImpostorGameController>().state;
    final eliminated = state.lastEliminatedPlayer;

    if (eliminated == null) {
      return const SizedBox.shrink();
    }

    final isImpostor = eliminated.role == Role.impostor;
    final roleName = isImpostor
        ? ImpostorStrings.roleImpostor
        : ImpostorStrings.roleCivilian;
    final hasWinner = state.winner != null;

    return ImpostorScaffold(
      title: ImpostorStrings.eliminationTitle,
      subtitle: ImpostorStrings.roundTitle(state.round),
      confirmExitOnBack: true,
      children: [
        EntranceAnimation(
          index: 0,
          child: ClaySurface(
            color: isImpostor ? ClayColors.coralLight : ClayColors.amberLight,
            gradient: isImpostor
                ? ClayColors.impostorGradient
                : ClayColors.handSlapGradient,
            shadowColor: isImpostor
                ? ClayColors.coralDeep
                : ClayColors.amberDeep,
            radius: ClayRadius.lg,
            padding: const EdgeInsets.all(ClaySpace.s20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClaySphere(
                  diameter: 64,
                  color: isImpostor
                      ? ClayColors.coralDeep
                      : ClayColors.amberDeep,
                  icon: isImpostor
                      ? Icons.person_search_rounded
                      : Icons.groups_rounded,
                  iconSize: 30,
                  hasHaloRing: true,
                ),
                const SizedBox(height: ClaySpace.s16),
                Text(
                  ImpostorStrings.playerEliminatedHeadline(eliminated.name),
                  style: ClayText.headline.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClaySpace.s12),
                ClaySurface(
                  color: ClayColors.white,
                  shadowColor: isImpostor
                      ? ClayColors.coralDeep
                      : ClayColors.amberDeep,
                  radius: ClayRadius.md,
                  width: double.infinity,
                  padding: const EdgeInsets.all(ClaySpace.s16),
                  child: Semantics(
                    liveRegion: true,
                    child: Column(
                      children: [
                        Text(
                          ImpostorStrings.revealedRoleLabel,
                          style: ClayText.caption.copyWith(
                            color: c.secondaryText,
                          ),
                        ),
                        const SizedBox(height: ClaySpace.s8),
                        RoleBadge(role: eliminated.role),
                        const SizedBox(height: ClaySpace.s10),
                        Text(
                          ImpostorStrings.playerWasRole(
                            eliminated.name,
                            roleName,
                          ),
                          style: ClayText.title.copyWith(color: c.ink),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: ClaySpace.s14),
                Text(
                  isImpostor
                      ? ImpostorStrings.eliminationImpostorMessage
                      : ImpostorStrings.eliminationCivilianMessage,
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
          child: ClayButton(
            label: hasWinner
                ? ImpostorStrings.seeFinalResult
                : ImpostorStrings.continueNextRound,
            icon: hasWinner
                ? Icons.emoji_events_rounded
                : Icons.arrow_forward_rounded,
            onTap: () => _continueNext(context),
          ),
        ),
      ],
    );
  }
}
