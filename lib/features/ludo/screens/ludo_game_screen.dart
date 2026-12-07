import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/ludo_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../impostor/widgets/impostor_scaffold.dart';
import '../models/ludo_models.dart';
import '../providers/ludo_controller.dart';
import '../widgets/ludo_board.dart';
import '../widgets/ludo_player_slot.dart';

class LudoGameScreen extends StatefulWidget {
  const LudoGameScreen({super.key});

  @override
  State<LudoGameScreen> createState() => _LudoGameScreenState();
}

class _LudoGameScreenState extends State<LudoGameScreen> {
  final FocusNode _keyboardFocusNode = FocusNode();
  bool _navigatedToResult = false;

  @override
  void dispose() {
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(
    FocusNode node,
    KeyEvent event,
    LudoController controller,
  ) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final state = controller.state;
    final key = event.logicalKey;

    if (state.phase == LudoPhase.roll &&
        (key == LogicalKeyboardKey.space ||
            key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.keyR)) {
      controller.rollDice(
        reduceMotion: MediaQuery.disableAnimationsOf(context),
      );
      return KeyEventResult.handled;
    }

    if (state.phase == LudoPhase.selectToken) {
      final validMoves = controller.currentValidMoves;
      int? index;
      if (key == LogicalKeyboardKey.digit1 ||
          key == LogicalKeyboardKey.numpad1) {
        index = 0;
      } else if (key == LogicalKeyboardKey.digit2 ||
          key == LogicalKeyboardKey.numpad2) {
        index = 1;
      } else if (key == LogicalKeyboardKey.digit3 ||
          key == LogicalKeyboardKey.numpad3) {
        index = 2;
      } else if (key == LogicalKeyboardKey.digit4 ||
          key == LogicalKeyboardKey.numpad4) {
        index = 3;
      }

      if (index != null && index < validMoves.length) {
        controller.selectToken(
          validMoves[index].id,
          reduceMotion: MediaQuery.disableAnimationsOf(context),
        );
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }

  Future<void> _showPauseDialog(
    BuildContext context,
    LudoController controller,
  ) async {
    final c = context.clay;
    await showDialog<void>(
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
                    LudoStrings.pauseDialogTitle,
                    style: ClayText.title.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s8),
                  Text(
                    LudoStrings.pauseDialogSubtitle,
                    style: ClayText.caption.copyWith(color: c.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s20),
                  ClayButton(
                    label: LudoStrings.resumeGameButton,
                    icon: Icons.play_arrow_rounded,
                    onTap: () => Navigator.of(dialogContext).pop(),
                  ),
                  const SizedBox(height: ClaySpace.s10),
                  ClayButton(
                    label: LudoStrings.exitToSetupButton,
                    icon: Icons.tune_rounded,
                    variant: ClayButtonVariant.coral,
                    onTap: () {
                      Navigator.of(dialogContext).pop();
                      controller.resetToSetup();
                      Navigator.of(context).popUntil(
                        (route) =>
                            route.settings.name == AppRoutes.ludo ||
                            route.isFirst,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCornerSlot({
    required LudoGameState state,
    required LudoController controller,
    required LudoColor color,
    required bool alignRight,
  }) {
    LudoPlayer? matchingPlayer;
    var playerIdx = -1;
    for (var i = 0; i < state.players.length; i++) {
      if (state.players[i].color == color) {
        matchingPlayer = state.players[i];
        playerIdx = i;
        break;
      }
    }

    final isActive =
        matchingPlayer != null &&
        state.currentPlayerIndex == playerIdx &&
        state.phase != LudoPhase.gameOver;

    final finishRank = matchingPlayer != null
        ? state.finishOrder.indexOf(matchingPlayer.id) + 1
        : 0;

    return LudoPlayerSlot(
      color: color,
      player: matchingPlayer,
      alignRight: alignRight,
      isActiveTurn: isActive,
      canRollDice: isActive && state.phase == LudoPhase.roll,
      isDiceAnimating: isActive && controller.isDiceAnimating,
      diceValue: isActive ? (state.diceValue ?? state.lastDiceValue) : null,
      rollId: state.rollId,
      diceSpinDuration: controller.diceRollDuration,
      finishRank: finishRank,
      onRollDice: (reduceMotion) =>
          controller.rollDice(reduceMotion: reduceMotion),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LudoController>();
    final state = controller.state;
    final validMoves = controller.currentValidMoves;
    final validIds = validMoves.map((t) => t.id).toSet();

    if (state.phase == LudoPhase.gameOver && !_navigatedToResult) {
      _navigatedToResult = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.ludoResult);
        }
      });
    } else if (state.phase != LudoPhase.gameOver) {
      _navigatedToResult = false;
    }

    return Focus(
      focusNode: _keyboardFocusNode,
      autofocus: true,
      onKeyEvent: (node, event) => _handleKeyEvent(node, event, controller),
      child: ImpostorScaffold(
        title: LudoStrings.title,
        onBack: () => _showPauseDialog(context, controller),
        children: [
          // 1. Slot Pemain Atas: Biru (kiri-atas) & Merah (kanan-atas)
          EntranceAnimation(
            index: 0,
            child: Row(
              children: [
                Expanded(
                  child: _buildCornerSlot(
                    state: state,
                    controller: controller,
                    color: LudoColor.blue,
                    alignRight: false,
                  ),
                ),
                const SizedBox(width: ClaySpace.s10),
                Expanded(
                  child: _buildCornerSlot(
                    state: state,
                    controller: controller,
                    color: LudoColor.red,
                    alignRight: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: ClaySpace.s12),

          // 2. Papan Ludo Persegi di Tengah
          EntranceAnimation(
            index: 1,
            child: LudoBoard(
              state: state,
              validTokenIds: validIds,
              moveStepDuration: controller.tokenStepDuration,
              onTokenTap: (id) => controller.selectToken(
                id,
                reduceMotion: MediaQuery.disableAnimationsOf(context),
              ),
            ),
          ),
          const SizedBox(height: ClaySpace.s12),

          // 3. Slot Pemain Bawah: Kuning (kiri-bawah) & Hijau (kanan-bawah)
          EntranceAnimation(
            index: 2,
            child: Row(
              children: [
                Expanded(
                  child: _buildCornerSlot(
                    state: state,
                    controller: controller,
                    color: LudoColor.yellow,
                    alignRight: false,
                  ),
                ),
                const SizedBox(width: ClaySpace.s10),
                Expanded(
                  child: _buildCornerSlot(
                    state: state,
                    controller: controller,
                    color: LudoColor.green,
                    alignRight: true,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
