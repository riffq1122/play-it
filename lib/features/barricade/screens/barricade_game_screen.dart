import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../theme/clay_colors.dart';
import '../../../theme/clay_tokens.dart';
import '../models/barricade_models.dart';
import '../providers/barricade_controller.dart';
import '../widgets/barricade_board_widget.dart';
import '../widgets/barricade_visuals.dart';
import 'barricade_result_screen.dart';

class BarricadeGameScreen extends StatefulWidget {
  const BarricadeGameScreen({
    super.key,
    this.controller,
    this.isPunishmentEnabled,
    this.punishmentType,
  });

  final BarricadeController? controller;
  final bool? isPunishmentEnabled;
  final BarricadePunishmentType? punishmentType;

  @override
  State<BarricadeGameScreen> createState() => _BarricadeGameScreenState();
}

class _BarricadeGameScreenState extends State<BarricadeGameScreen> {
  bool _hasNavigatedToResult = false;

  BarricadeController get _effectiveController =>
      widget.controller ?? BarricadeController.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.isPunishmentEnabled != null) {
        _effectiveController.setChallengesEnabled(widget.isPunishmentEnabled!);
      }
      if (widget.punishmentType != null) {
        _effectiveController.setPunishmentType(widget.punishmentType!);
      }
      if (_effectiveController.players.isEmpty) {
        _effectiveController.startGame();
      }
    });
  }

  /// Perilaku sama seperti gameplay Impostor: tampilkan dialog konfirmasi
  /// keluar, lalu kembali ke halaman Setup Barricade jika pemain memilih Keluar.
  Future<void> _confirmExit(BuildContext context) async {
    final shouldExit = await showBarricadeExitDialog(context);
    if (!shouldExit || !context.mounted) return;
    Navigator.of(context).pop();
  }

  void _navigateToResultIfNeeded(BarricadeController controller) {
    if (_hasNavigatedToResult) return;
    if (!controller.isGameOver || controller.winner == null) return;
    _hasNavigatedToResult = true;
    final effectivePunishmentEnabled =
        widget.isPunishmentEnabled ?? controller.challengesEnabled;
    final effectivePunishmentType =
        widget.punishmentType ?? controller.punishmentType;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => BarricadeResultScreen(
            controller: controller,
            isPunishmentEnabled: effectivePunishmentEnabled,
            punishmentType: effectivePunishmentType,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ChangeNotifierProvider<BarricadeController>.value(
      value: _effectiveController,
      child: Consumer<BarricadeController>(
        builder: (context, controller, _) {
          _navigateToResultIfNeeded(controller);

          final players = controller.players;
          if (players.isEmpty) {
            return Scaffold(
              backgroundColor: c.background,
              body: const SizedBox.shrink(),
            );
          }

          final hasLeftPlayer = players.length >= 3;
          final hasRightPlayer = players.length >= 4;
          final isWallMode =
              controller.actionMode == BarricadeActionMode.placeWall;
          final validationError =
              (controller.previewValidation?.isValid == false)
                  ? controller.previewValidation?.errorMessage
                  : null;

          Widget buildStation(int playerIndex, {required bool isSidePanel}) {
            final isTurn = controller.currentTurnIndex == playerIndex;
            return BarricadeSidePlayerPanel(
              player: players[playerIndex],
              isCurrentTurn: isTurn,
              isWallModeActive: isTurn && isWallMode,
              canConfirmWall: isTurn && controller.canConfirmWallPlacement,
              validationError: isTurn ? validationError : null,
              onToggleWallMode: () =>
                  controller.togglePlaceWallFromPanel(playerIndex),
              onRotateWall: controller.toggleWallOrientation,
              onConfirmWall: controller.confirmWallPlacement,
              isSidePanel: isSidePanel,
            );
          }

          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (didPop) return;
              _confirmExit(context);
            },
            child: Scaffold(
            backgroundColor: c.background,
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxW = constraints.maxWidth;
                  final maxH = constraints.maxHeight;

                  // Lebar slot panel samping Kiri/Kanan yang sudah dirampingkan
                  const sidePanelThickness = 42.0;
                  const gap = ClaySpace.s12; // 12 px konsisten antar panel & papan

                  final horizontalReserved = (hasLeftPlayer || hasRightPlayer)
                      ? (sidePanelThickness * 2) + (gap * 2) + 16.0
                      : 24.0;
                  const verticalReserved = 180.0;

                  final availableW =
                      (maxW - horizontalReserved).clamp(190.0, 440.0);
                  final availableH =
                      (maxH - verticalReserved).clamp(190.0, 440.0);
                  final boardSide = math.min(availableW, availableH);

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      // 1. Grup Papan 9x9 + 4 Panel Pemain Terpusat di Tengah Layar
                      // dengan jarak konsisten 12 px antara sisi papan dan masing-masing panel.
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Panel Atas — Pemain 1 (Biru, Rotasi 180°), persis di tengah horizontal
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: boardSide),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: RotatedBox(
                                  quarterTurns: 2,
                                  child: buildStation(0, isSidePanel: false),
                                ),
                              ),
                            ),
                            const SizedBox(height: gap),

                            // Baris Tengah: Panel Kiri + Papan 9x9 + Panel Kanan
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                if (hasLeftPlayer || hasRightPlayer) ...[
                                  SizedBox(
                                    width: sidePanelThickness,
                                    height: boardSide,
                                    child: hasLeftPlayer
                                        ? Center(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: RotatedBox(
                                                quarterTurns: 1,
                                                child: buildStation(
                                                  2,
                                                  isSidePanel: true,
                                                ),
                                              ),
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  const SizedBox(width: gap),
                                ],

                                // Papan 9x9 Tepat di Pusat
                                SizedBox(
                                  width: boardSide,
                                  height: boardSide,
                                  child: BarricadeBoardWidget(
                                    players: players,
                                    walls: controller.walls,
                                    currentTurnIndex:
                                        controller.currentTurnIndex,
                                    actionMode: controller.actionMode,
                                    validPawnMoves: controller.validPawnMoves,
                                    previewWall: controller.previewWall,
                                    isPreviewValid:
                                        controller.previewValidation?.isValid ??
                                            false,
                                    onCellTap: controller.onCellTapped,
                                    onGrooveTap: controller.selectWallPreview,
                                  ),
                                ),

                                if (hasLeftPlayer || hasRightPlayer) ...[
                                  const SizedBox(width: gap),
                                  SizedBox(
                                    width: sidePanelThickness,
                                    height: boardSide,
                                    child: hasRightPlayer
                                        ? Center(
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: RotatedBox(
                                                quarterTurns: 3,
                                                child: buildStation(
                                                  3,
                                                  isSidePanel: true,
                                                ),
                                              ),
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: gap),

                            // Panel Bawah — Pemain 2 (Oranye, Rotasi 0°), persis di tengah horizontal
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: boardSide),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: buildStation(1, isSidePanel: false),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 2. Tombol Kembali (←) Melayang di Pojok Kiri Atas (gaya Impostor)
                      Positioned(
                        top: ClaySpace.s12,
                        left: ClaySpace.s12,
                        child: BarricadeBackButton(
                          onTap: () => _confirmExit(context),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            ),
          );
        },
      ),
    );
  }
}
