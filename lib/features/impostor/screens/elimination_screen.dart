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

class EliminationScreen extends StatefulWidget {
  const EliminationScreen({super.key});

  @override
  State<EliminationScreen> createState() => _EliminationScreenState();
}

class _EliminationScreenState extends State<EliminationScreen> {
  final TextEditingController _guessController = TextEditingController();

  @override
  void dispose() {
    _guessController.dispose();
    super.dispose();
  }

  void _submitGuess(ImpostorGameController controller) {
    final text = _guessController.text.trim();
    if (text.isEmpty) return;
    controller.submitMrWhiteGuess(text);
  }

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
    final controller = context.watch<ImpostorGameController>();
    final state = controller.state;
    final eliminated = state.lastEliminatedPlayer;

    if (eliminated == null) {
      return const SizedBox.shrink();
    }

    final role = eliminated.role;
    final String roleName;
    final Color surfaceColor;
    final LinearGradient gradient;
    final Color accentColor;
    final IconData roleIcon;
    final String statusMessage;

    switch (role) {
      case Role.impostor:
        roleName = ImpostorStrings.roleImpostor;
        surfaceColor = ClayColors.coralLight;
        gradient = ClayColors.impostorGradient;
        accentColor = ClayColors.coralDeep;
        roleIcon = Icons.person_search_rounded;
        statusMessage = ImpostorStrings.eliminationImpostorMessage;
        break;
      case Role.mrWhite:
        roleName = ImpostorStrings.roleMrWhite;
        surfaceColor = ClayColors.lavenderLight;
        gradient = ClayColors.spinWheelGradient;
        accentColor = ClayColors.lavenderDeep;
        roleIcon = Icons.help_outline_rounded;
        if (state.awaitingMrWhiteGuess) {
          statusMessage = ImpostorStrings.eliminationMrWhiteMessage;
        } else if (state.mrWhiteGuessCorrect == true) {
          statusMessage = ImpostorStrings.mrWhiteGuessCorrectMessage;
        } else {
          statusMessage = ImpostorStrings.mrWhiteGuessWrongMessage;
        }
        break;
      case Role.civilian:
        roleName = ImpostorStrings.roleCivilian;
        surfaceColor = ClayColors.amberLight;
        gradient = ClayColors.handSlapGradient;
        accentColor = ClayColors.amberDeep;
        roleIcon = Icons.groups_rounded;
        statusMessage = ImpostorStrings.eliminationCivilianMessage;
        break;
    }

    final hasWinner = state.winner != null;

    return ImpostorScaffold(
      title: ImpostorStrings.eliminationTitle,
      subtitle: ImpostorStrings.roundTitle(state.round),
      confirmExitOnBack: true,
      children: [
        EntranceAnimation(
          index: 0,
          child: ClaySurface(
            color: surfaceColor,
            gradient: gradient,
            shadowColor: accentColor,
            radius: ClayRadius.lg,
            padding: const EdgeInsets.all(ClaySpace.s20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClaySphere(
                  diameter: 64,
                  color: accentColor,
                  icon: roleIcon,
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
                  shadowColor: accentColor,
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
                  statusMessage,
                  style: ClayText.caption.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
                if (state.awaitingMrWhiteGuess) ...[
                  const SizedBox(height: ClaySpace.s16),
                  ClaySurface(
                    color: ClayColors.white,
                    shadowColor: accentColor,
                    radius: ClayRadius.md,
                    padding: const EdgeInsets.symmetric(
                      horizontal: ClaySpace.s14,
                      vertical: ClaySpace.s8,
                    ),
                    child: TextField(
                      controller: _guessController,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _submitGuess(controller),
                      style: ClayText.cardTitleSm.copyWith(color: c.ink),
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: ImpostorStrings.mrWhiteGuessPrompt,
                        labelStyle: ClayText.caption.copyWith(
                          color: c.secondaryText,
                        ),
                        hintText: ImpostorStrings.mrWhiteGuessHint,
                        hintStyle: ClayText.caption.copyWith(
                          color: c.secondaryText,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: ClaySpace.s4,
                        ),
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
          child: state.awaitingMrWhiteGuess
              ? ClayButton(
                  label: ImpostorStrings.submitGuessButton,
                  icon: Icons.check_circle_outline_rounded,
                  enabled: _guessController.text.trim().isNotEmpty,
                  onTap: () => _submitGuess(controller),
                )
              : ClayButton(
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
