import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/app_audio_service.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../models/role.dart';
import '../providers/impostor_game_controller.dart';
import '../widgets/impostor_scaffold.dart';

class WordRevealScreen extends StatefulWidget {
  const WordRevealScreen({super.key});

  @override
  State<WordRevealScreen> createState() => _WordRevealScreenState();
}

class _WordRevealScreenState extends State<WordRevealScreen> {
  bool _isRevealed = false;

  void _showWord() {
    AppAudioService.instance.playSfx(SfxType.cardFlip);
    setState(() => _isRevealed = true);
  }

  void _hideAndNext(ImpostorGameController controller) {
    setState(() => _isRevealed = false);
    final shouldStartDiscussion = controller.advanceRevealOrStartDiscussion();
    if (shouldStartDiscussion && mounted) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.impostorPlay);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final controller = context.watch<ImpostorGameController>();
    final state = controller.state;
    final player = state.currentRevealPlayer;

    if (player == null) {
      return const SizedBox.shrink();
    }

    final totalPlayers = state.players.length;
    final currentNumber = state.revealIndex + 1;
    final sphereColor =
        ClayColors.players[player.id % ClayColors.players.length];
    final isMrWhite = player.role == Role.mrWhite || player.word == null;

    return ImpostorScaffold(
      title: ImpostorStrings.turnOf(player.name),
      subtitle: ImpostorStrings.playerProgress(currentNumber, totalPlayers),
      confirmExitOnBack: true,
      children: [
        EntranceAnimation(
          index: 0,
          child: ClaySurface(
            color: _isRevealed ? ClayColors.mintLight : ClayColors.skyLight,
            gradient: _isRevealed
                ? ClayColors.barricadeGradient
                : ClayColors.ludoGradient,
            shadowColor: _isRevealed
                ? ClayColors.mintDeep
                : ClayColors.skyDeep,
            radius: ClayRadius.lg,
            padding: const EdgeInsets.all(ClaySpace.s20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClayBadge(
                  text: ImpostorStrings.playerProgress(
                    currentNumber,
                    totalPlayers,
                  ),
                  backgroundColor: ClayColors.white,
                  textColor: ClayColors.navy,
                ),
                const SizedBox(height: ClaySpace.s16),
                ClaySphere(
                  diameter: 64,
                  color: _isRevealed ? ClayColors.mintDeep : sphereColor,
                  icon: _isRevealed
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                  iconSize: 30,
                  hasHaloRing: true,
                ),
                const SizedBox(height: ClaySpace.s16),
                Text(
                  ImpostorStrings.turnOf(player.name),
                  style: ClayText.title.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClaySpace.s10),
                if (!_isRevealed) ...[
                  Text(
                    ImpostorStrings.passPhoneInstruction,
                    style: ClayText.caption.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s16),
                  ClaySurface(
                    color: ClayColors.white,
                    shadowColor: ClayColors.skyDeep,
                    radius: ClayRadius.md,
                    width: double.infinity,
                    padding: const EdgeInsets.all(ClaySpace.s16),
                    child: Column(
                      children: [
                        ExcludeSemantics(
                          child: Icon(
                            Icons.lock_rounded,
                            size: 28,
                            color: c.secondaryText,
                          ),
                        ),
                        const SizedBox(height: ClaySpace.s8),
                        Text(
                          ImpostorStrings.tapToRevealPrompt,
                          style: ClayText.cardTitleSm.copyWith(
                            color: c.secondaryText,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  Text(
                    ImpostorStrings.secretWordHeader,
                    style: ClayText.caption.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s10),
                  ClaySurface(
                    color: ClayColors.white,
                    shadowColor: ClayColors.mintDeep,
                    radius: ClayRadius.md,
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: ClaySpace.s20,
                      vertical: ClaySpace.s20,
                    ),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        isMrWhite
                            ? ImpostorStrings.mrWhiteNoWordMessage
                            : player.word!,
                        style: (isMrWhite ? ClayText.title : ClayText.headline)
                            .copyWith(color: c.ink),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: ClaySpace.s12),
                  Text(
                    isMrWhite
                        ? ImpostorStrings.mrWhiteRememberHint
                        : ImpostorStrings.rememberWordHint,
                    style: ClayText.caption.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        EntranceAnimation(
          index: 1,
          child: !_isRevealed
              ? ClayButton(
                  label: ImpostorStrings.showWordButton,
                  icon: Icons.visibility_rounded,
                  onTap: _showWord,
                )
              : ClayButton(
                  label: state.isLastRevealPlayer
                      ? ImpostorStrings.hideAndStartDiscussionButton
                      : ImpostorStrings.hideAndNextButton,
                  icon: Icons.visibility_off_rounded,
                  variant: ClayButtonVariant.secondary,
                  onTap: () => _hideAndNext(controller),
                ),
        ),
      ],
    );
  }
}
