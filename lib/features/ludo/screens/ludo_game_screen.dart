import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../core/strings/ludo_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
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

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;

    final controller = context.read<LudoController>();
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

  Future<void> _showPauseDialog(BuildContext context) async {
    final c = context.clay;
    final controller = context.read<LudoController>();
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

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    return Selector<LudoController, bool>(
      selector: (_, controller) => controller.state.phase == LudoPhase.gameOver,
      child: Focus(
        focusNode: _keyboardFocusNode,
        autofocus: true,
        onKeyEvent: _handleKeyEvent,
        child: Scaffold(
          backgroundColor: c.background,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final mediaPadding = MediaQuery.paddingOf(context);
              final fullH = constraints.maxHeight;
              final safeW = (constraints.maxWidth -
                      mediaPadding.left -
                      mediaPadding.right)
                  .clamp(0.0, double.infinity);
              final constrainedW = math.min(safeW, 620.0);
              final innerW = (constrainedW - (ClaySpace.s8 * 2))
                  .clamp(0.0, double.infinity);

              final headerTop = mediaPadding.top + ClaySpace.s8;
              final minTop = headerTop + ClaySize.minTouch + ClaySpace.s8;
              final minBottom = mediaPadding.bottom + ClaySpace.s8;
              final usableH = (fullH - minTop - minBottom).clamp(0.0, fullH);

              // Tinggi 2 baris slot pemain (2 * 80) + 2 jarak (2 * 8).
              const reservedSlotsHeight = 176.0;
              final maxBoardByHeight = (usableH - reservedSlotsHeight)
                  .clamp(0.0, innerW);
              final boardSide = math.min(innerW, maxBoardByHeight);
              final contentWidth = math
                  .max(boardSide, 276.0)
                  .clamp(0.0, innerW);

              // Posisikan papan tepat di titik tengah layar HP,
              // dan jaga agar tidak menabrak header atas atau safe area bawah.
              final estimatedGroupH = boardSide + reservedSlotsHeight;
              final maxAllowedTop = math.max(
                minTop,
                fullH - minBottom - estimatedGroupH,
              );
              final idealTop = (fullH - estimatedGroupH) / 2.0;
              final groupTop = idealTop.clamp(minTop, maxAllowedTop);

              return Padding(
                padding: EdgeInsets.only(
                  left: mediaPadding.left,
                  right: mediaPadding.right,
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: constrainedW,
                    height: fullH,
                    child: Stack(
                      children: [
                        // Header mengambang di area atas agar papan bisa tepat di tengah layar HP
                        Positioned(
                          top: headerTop,
                          left: ClaySpace.s8,
                          right: ClaySpace.s8,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ClayPressable(
                                onTap: () => _showPauseDialog(context),
                                semanticLabel:
                                    ImpostorStrings.backButtonSemanticLabel,
                                builder: (context, pressed) => ClaySurface(
                                  color: ClayColors.white,
                                  shadowColor: ClayColors.skyDeep,
                                  radius: ClayRadius.sm,
                                  pressed: pressed,
                                  width: ClaySize.minTouch,
                                  height: ClaySize.minTouch,
                                  child: Center(
                                    child: ExcludeSemantics(
                                      child: Icon(
                                        Icons.arrow_back_rounded,
                                        size: 22,
                                        color: c.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: ClaySpace.s10),
                              Expanded(
                                child: Text(
                                  LudoStrings.title,
                                  style: ClayText.headline.copyWith(
                                    color: c.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Grup Slot Atas + Papan Ludo + Slot Bawah terpusat di tengah layar HP
                        Positioned(
                          top: groupTop,
                          bottom: minBottom,
                          left: ClaySpace.s8,
                          right: ClaySpace.s8,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: SizedBox(
                              width: contentWidth,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // 1. Slot Pemain Atas: Biru (kiri-atas) & Merah (kanan-atas)
                                  const EntranceAnimation(
                                    index: 0,
                                    child: _TopPlayerSlotsRow(),
                                  ),
                                  const SizedBox(height: ClaySpace.s8),

                                  // 2. Papan Ludo Persegi di Tengah (tetap di layar tanpa scroll)
                                  const Flexible(
                                    child: EntranceAnimation(
                                      index: 1,
                                      child: Center(
                                        heightFactor: 1.0,
                                        child: _BoardSection(),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: ClaySpace.s8),

                                  // 3. Slot Pemain Bawah: Kuning (kiri-bawah) & Hijau (kanan-bawah)
                                  const EntranceAnimation(
                                    index: 2,
                                    child: _BottomPlayerSlotsRow(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
      builder: (context, isGameOver, child) {
        if (isGameOver && !_navigatedToResult) {
          _navigatedToResult = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              Navigator.of(context).pushReplacementNamed(AppRoutes.ludoResult);
            }
          });
        } else if (!isGameOver) {
          _navigatedToResult = false;
        }
        return child!;
      },
    );
  }
}

class _TopPlayerSlotsRow extends StatelessWidget {
  const _TopPlayerSlotsRow();

  @override
  Widget build(BuildContext context) {
    return const _PlayerSlotsRow(
      leftColor: LudoColor.blue,
      rightColor: LudoColor.red,
    );
  }
}

class _BottomPlayerSlotsRow extends StatelessWidget {
  const _BottomPlayerSlotsRow();

  @override
  Widget build(BuildContext context) {
    return const _PlayerSlotsRow(
      leftColor: LudoColor.yellow,
      rightColor: LudoColor.green,
    );
  }
}

class _PlayerSlotsRow extends StatelessWidget {
  const _PlayerSlotsRow({
    required this.leftColor,
    required this.rightColor,
  });

  final LudoColor leftColor;
  final LudoColor rightColor;

  Widget _buildCornerSlot({
    required BuildContext context,
    required _PlayerSlotsSnapshot snapshot,
    required LudoColor color,
    required bool alignRight,
  }) {
    LudoPlayer? matchingPlayer;
    var playerIdx = -1;
    for (var i = 0; i < snapshot.players.length; i++) {
      if (snapshot.players[i].color == color) {
        matchingPlayer = snapshot.players[i];
        playerIdx = i;
        break;
      }
    }

    final isActive =
        matchingPlayer != null &&
        snapshot.currentPlayerIndex == playerIdx &&
        snapshot.phase != LudoPhase.gameOver;

    final finishRank = matchingPlayer != null
        ? snapshot.finishOrder.indexOf(matchingPlayer.id) + 1
        : 0;

    return LudoPlayerSlot(
      color: color,
      player: matchingPlayer,
      alignRight: alignRight,
      isActiveTurn: isActive,
      canRollDice: isActive && snapshot.phase == LudoPhase.roll,
      isDiceAnimating: isActive && snapshot.isDiceAnimating,
      diceValue: isActive ? (snapshot.diceValue ?? snapshot.lastDiceValue) : null,
      rollId: snapshot.rollId,
      diceSpinDuration: snapshot.diceSpinDuration,
      finishRank: finishRank,
      onRollDice: (reduceMotion) =>
          context.read<LudoController>().rollDice(reduceMotion: reduceMotion),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Selector<LudoController, _PlayerSlotsSnapshot>(
      selector: (_, controller) =>
          _PlayerSlotsSnapshot.fromController(controller),
      builder: (context, snapshot, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildCornerSlot(
              context: context,
              snapshot: snapshot,
              color: leftColor,
              alignRight: false,
            ),
            _buildCornerSlot(
              context: context,
              snapshot: snapshot,
              color: rightColor,
              alignRight: true,
            ),
          ],
        );
      },
    );
  }
}

class _BoardSection extends StatelessWidget {
  const _BoardSection();

  @override
  Widget build(BuildContext context) {
    return Selector<LudoController, _BoardSnapshot>(
      selector: (_, controller) => _BoardSnapshot.fromController(controller),
      builder: (context, snapshot, _) {
        return RepaintBoundary(
          child: LudoBoard(
            state: snapshot.state,
            validTokenIds: snapshot.validIds,
            moveStepDuration: snapshot.moveStepDuration,
            captureReturnStepDuration: snapshot.captureReturnStepDuration,
            captureReturnYardDuration: snapshot.captureReturnYardDuration,
            onTokenTap: (id) => context.read<LudoController>().selectToken(
              id,
              reduceMotion: MediaQuery.disableAnimationsOf(context),
            ),
          ),
        );
      },
    );
  }
}

@immutable
class _PlayerSlotsSnapshot {
  const _PlayerSlotsSnapshot({
    required this.players,
    required this.currentPlayerIndex,
    required this.phase,
    required this.isDiceAnimating,
    required this.diceValue,
    required this.lastDiceValue,
    required this.rollId,
    required this.finishOrder,
    required this.diceSpinDuration,
  });

  factory _PlayerSlotsSnapshot.fromController(LudoController controller) {
    final state = controller.state;
    return _PlayerSlotsSnapshot(
      players: state.players,
      currentPlayerIndex: state.currentPlayerIndex,
      phase: state.phase,
      isDiceAnimating: controller.isDiceAnimating,
      diceValue: state.diceValue,
      lastDiceValue: state.lastDiceValue,
      rollId: state.rollId,
      finishOrder: state.finishOrder,
      diceSpinDuration: controller.diceRollDuration,
    );
  }

  final List<LudoPlayer> players;
  final int currentPlayerIndex;
  final LudoPhase phase;
  final bool isDiceAnimating;
  final int? diceValue;
  final int lastDiceValue;
  final int rollId;
  final List<String> finishOrder;
  final Duration diceSpinDuration;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _PlayerSlotsSnapshot &&
          runtimeType == other.runtimeType &&
          currentPlayerIndex == other.currentPlayerIndex &&
          phase == other.phase &&
          isDiceAnimating == other.isDiceAnimating &&
          diceValue == other.diceValue &&
          lastDiceValue == other.lastDiceValue &&
          rollId == other.rollId &&
          diceSpinDuration == other.diceSpinDuration &&
          listEquals(players, other.players) &&
          listEquals(finishOrder, other.finishOrder);

  @override
  int get hashCode => Object.hash(
        Object.hashAll(players),
        currentPlayerIndex,
        phase,
        isDiceAnimating,
        diceValue,
        lastDiceValue,
        rollId,
        Object.hashAll(finishOrder),
        diceSpinDuration,
      );
}

@immutable
class _BoardSnapshot {
  const _BoardSnapshot({
    required this.state,
    required this.validIds,
    required this.moveStepDuration,
    required this.captureReturnStepDuration,
    required this.captureReturnYardDuration,
  });

  factory _BoardSnapshot.fromController(LudoController controller) {
    return _BoardSnapshot(
      state: controller.state,
      validIds: controller.currentValidMoves.map((t) => t.id).toSet(),
      moveStepDuration: controller.tokenStepDuration,
      captureReturnStepDuration: controller.captureReturnStepDuration,
      captureReturnYardDuration: controller.captureReturnYardDuration,
    );
  }

  final LudoGameState state;
  final Set<String> validIds;
  final Duration moveStepDuration;
  final Duration captureReturnStepDuration;
  final Duration captureReturnYardDuration;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _BoardSnapshot &&
          runtimeType == other.runtimeType &&
          state == other.state &&
          moveStepDuration == other.moveStepDuration &&
          captureReturnStepDuration == other.captureReturnStepDuration &&
          captureReturnYardDuration == other.captureReturnYardDuration &&
          setEquals(validIds, other.validIds);

  @override
  int get hashCode => Object.hash(
        state,
        moveStepDuration,
        captureReturnStepDuration,
        captureReturnYardDuration,
        Object.hashAllUnordered(validIds),
      );
}
