import 'package:flutter/material.dart';

import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../models/barricade_models.dart';
import 'barricade_visuals.dart';

/// Papan grid 9x9 Barricade yang dibuat secara prosedural dengan Flutter & palet `design.md`.
/// Menampilkan:
/// - 81 petak menyatu tanpa celah (gapless) agar hemat ruang dan terasa lebih lega, dengan petak tujuan "FINISH" di `(4, 4)`.
/// - Indikator jalur halus dari titik tengah masing-masing sisi pemain menuju `FINISH`.
/// - Sorotan (highlight) petak langkah pion yang valid secara otomatis saat giliran tiba.
/// - Pion Clay 3D yang seragam untuk keempat pemain.
/// - Batang barikade terpasang maupun pratinjau garis (hijau=valid, merah=invalid; ketuk hijau lagi untuk pasang).
class BarricadeBoardWidget extends StatelessWidget {
  const BarricadeBoardWidget({
    super.key,
    required this.players,
    required this.walls,
    required this.currentTurnIndex,
    required this.actionMode,
    required this.validPawnMoves,
    required this.previewWall,
    required this.isPreviewValid,
    required this.onCellTap,
    required this.onGrooveTap,
  });

  final List<BarricadePlayer> players;
  final List<BarricadeWall> walls;
  final int currentTurnIndex;
  final BarricadeActionMode actionMode;
  final List<GridCoord> validPawnMoves;
  final BarricadeWall? previewWall;
  final bool isPreviewValid;
  final void Function(int row, int col) onCellTap;
  final void Function(int anchorRow, int anchorCol) onGrooveTap;

  Color? _laneTintForCell(GridCoord coord, int playerCount) {
    if (coord == GridCoord.center) return null;
    // Jalur Atas (Biru - Pemain 1): (0..3, 4)
    if (coord.col == 4 && coord.row < 4) {
      return ClayColors.player1.withValues(alpha: 0.14);
    }
    // Jalur Bawah (Oranye - Pemain 2): (5..8, 4)
    if (coord.col == 4 && coord.row > 4) {
      return ClayColors.player2.withValues(alpha: 0.18);
    }
    // Jalur Kiri (Hijau - Pemain 3): (4, 0..3)
    if (playerCount >= 3 && coord.row == 4 && coord.col < 4) {
      return ClayColors.player4.withValues(alpha: 0.14);
    }
    // Jalur Kanan (Merah - Pemain 4): (4, 5..8)
    if (playerCount >= 4 && coord.row == 4 && coord.col > 4) {
      return ClayColors.player3.withValues(alpha: 0.14);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    // Pra-komputasi lookup O(1) agar grid 9x9 tidak melakukan 81x scan linear & alokasi list setiap build.
    final playersByCoord = <GridCoord, List<BarricadePlayer>>{};
    for (final player in players) {
      (playersByCoord[player.position] ??= <BarricadePlayer>[]).add(player);
    }
    final validMoveSet = validPawnMoves.toSet();
    bool isHighlightedCell(int r, int col) {
      if (r < 0 || r >= 9 || col < 0 || col >= 9) return false;
      final coord = GridCoord(r, col);
      return coord == GridCoord.center || validMoveSet.contains(coord);
    }

    const frameRadius = ClayRadius.md;
    const framePadding = ClaySpace.s6;
    const innerGridRadius = frameRadius - framePadding;
    final gridLineColor = Color.lerp(c.border, c.innerShade, 0.45)!;

    return AspectRatio(
      aspectRatio: 1.0,
      child: RepaintBoundary(
        child: ClaySurface(
          color: c.well,
          shadowColor: ClayColors.skyDeep,
          radius: frameRadius,
          padding: const EdgeInsets.all(framePadding),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final boardSide = constraints.maxWidth;
              final cellSize = boardSide / 9.0;
              final isWallMode = actionMode == BarricadeActionMode.placeWall;

              return RepaintBoundary(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapUp: isWallMode
                      ? (details) {
                          final local = details.localPosition;
                          final approxCol = ((local.dx - cellSize) / cellSize)
                              .round()
                              .clamp(0, 7);
                          final approxRow = ((local.dy - cellSize) / cellSize)
                              .round()
                              .clamp(0, 7);
                          onGrooveTap(approxRow, approxCol);
                        }
                      : null,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // 1. 9x9 Petak Papan menyatu tanpa gap antar kotak
                      Positioned.fill(
                        child: DecoratedBox(
                          position: DecorationPosition.foreground,
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(innerGridRadius),
                            border: Border.all(
                              color: gridLineColor,
                              width: 1.2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius:
                                BorderRadius.circular(innerGridRadius),
                            child: ColoredBox(
                              color: c.surface,
                              child: Stack(
                                children: [
                                  for (var row = 0; row < 9; row++)
                                    for (var col = 0; col < 9; col++)
                                      Positioned(
                                        left: col * cellSize,
                                        top: row * cellSize,
                                        width: cellSize,
                                        height: cellSize,
                                        child: _BoardCell(
                                          coord: GridCoord(row, col),
                                          cellSize: cellSize,
                                          gridLineColor: gridLineColor,
                                          showRightDivider: col < 8 &&
                                              !isHighlightedCell(row, col + 1),
                                          showBottomDivider: row < 8 &&
                                              !isHighlightedCell(row + 1, col),
                                          laneTint: _laneTintForCell(
                                            GridCoord(row, col),
                                            players.length,
                                          ),
                                          playersAtCell: playersByCoord[
                                                  GridCoord(row, col)] ??
                                              const <BarricadePlayer>[],
                                          currentTurnIndex: currentTurnIndex,
                                          isValidMoveTarget: validMoveSet
                                              .contains(GridCoord(row, col)),
                                          onTap: isWallMode
                                              ? null
                                              : () => onCellTap(row, col),
                                        ),
                                      ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // 2. Titik bantu persimpangan garis grid saat mode Pasang Garis aktif
                      if (isWallMode)
                        for (var r = 0; r < 8; r++)
                          for (var col = 0; col < 8; col++)
                            Positioned(
                              left: (col + 1) * cellSize - 9,
                              top: (r + 1) * cellSize - 9,
                              width: 18,
                              height: 18,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => onGrooveTap(r, col),
                                child: Center(
                                  child: Container(
                                    width: 6.5,
                                    height: 6.5,
                                    decoration: BoxDecoration(
                                      color: ClayColors.skyDeep
                                          .withValues(alpha: 0.45),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                      // 3. Garis Barikade yang sudah terpasang
                      for (final wall in walls)
                        _buildWallPositioned(
                          wall: wall,
                          cellSize: cellSize,
                          color: BarricadePlayer.colorOf(wall.ownerIndex),
                          isPreview: false,
                          onTapPreview: null,
                        ),

                      // 4. Pratinjau Garis Barikade (Hijau = Valid, Merah = Tidak Valid/Kurung Total)
                      if (previewWall != null)
                        _buildWallPositioned(
                          wall: previewWall!,
                          cellSize: cellSize,
                          color: isPreviewValid
                              ? ClayColors.mintDeep
                              : ClayColors.coralDeep,
                          isPreview: true,
                          onTapPreview: isPreviewValid
                              ? () => onGrooveTap(
                                    previewWall!.anchorRow,
                                    previewWall!.anchorCol,
                                  )
                              : null,
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildWallPositioned({
    required BarricadeWall wall,
    required double cellSize,
    required Color color,
    required bool isPreview,
    required VoidCallback? onTapPreview,
  }) {
    const wallEndInset = 2.0;
    final spanLength = (cellSize * 2) - (wallEndInset * 2);
    final barThickness = (cellSize * 0.21).clamp(7.0, 8.5);

    if (wall.orientation == BarricadeOrientation.horizontal) {
      final left = (wall.anchorCol * cellSize) + wallEndInset;
      final top = ((wall.anchorRow + 1) * cellSize) - (barThickness / 2);
      final bar = BarricadeCapsuleBar(
        color: color,
        orientation: BarricadeOrientation.horizontal,
        width: spanLength,
        height: barThickness,
        isPreview: isPreview,
      );
      return Positioned(
        left: left,
        top: top,
        width: spanLength,
        height: barThickness,
        child: onTapPreview != null
            ? GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTapPreview,
                child: bar,
              )
            : IgnorePointer(child: bar),
      );
    } else {
      final left = ((wall.anchorCol + 1) * cellSize) - (barThickness / 2);
      final top = (wall.anchorRow * cellSize) + wallEndInset;
      final bar = BarricadeCapsuleBar(
        color: color,
        orientation: BarricadeOrientation.vertical,
        width: barThickness,
        height: spanLength,
        isPreview: isPreview,
      );
      return Positioned(
        left: left,
        top: top,
        width: barThickness,
        height: spanLength,
        child: onTapPreview != null
            ? GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTapPreview,
                child: bar,
              )
            : IgnorePointer(child: bar),
      );
    }
  }
}

class _BoardCell extends StatelessWidget {
  const _BoardCell({
    required this.coord,
    required this.cellSize,
    required this.gridLineColor,
    required this.showRightDivider,
    required this.showBottomDivider,
    required this.laneTint,
    required this.playersAtCell,
    required this.currentTurnIndex,
    required this.isValidMoveTarget,
    required this.onTap,
  });

  final GridCoord coord;
  final double cellSize;
  final Color gridLineColor;
  final bool showRightDivider;
  final bool showBottomDivider;
  final Color? laneTint;
  final List<BarricadePlayer> playersAtCell;
  final int currentTurnIndex;
  final bool isValidMoveTarget;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final isCenterFinish = coord == GridCoord.center;
    final isHighlighted = isValidMoveTarget || isCenterFinish;

    final Color bgColor;
    final Gradient? bgGradient;
    final Color highlightBorderColor;

    if (isValidMoveTarget) {
      bgColor = ClayColors.mintLight;
      bgGradient = ClayColors.barricadeGradient;
      highlightBorderColor = ClayColors.mintDeep;
    } else if (isCenterFinish) {
      bgColor = ClayColors.primary;
      bgGradient = ClayColors.todGradient;
      highlightBorderColor = ClayColors.violetDeep;
    } else if (laneTint != null) {
      bgColor = Color.alphaBlend(laneTint!, c.surface);
      bgGradient = null;
      highlightBorderColor = gridLineColor;
    } else {
      bgColor = c.surface;
      bgGradient = null;
      highlightBorderColor = gridLineColor;
    }

    final BoxBorder border = isHighlighted
        ? Border.all(color: highlightBorderColor, width: 1.6)
        : Border(
            right: showRightDivider
                ? BorderSide(color: gridLineColor, width: 1.0)
                : BorderSide.none,
            bottom: showBottomDivider
                ? BorderSide(color: gridLineColor, width: 1.0)
                : BorderSide.none,
          );

    final cellContent = Container(
      decoration: BoxDecoration(
        color: bgGradient == null ? bgColor : null,
        gradient: bgGradient,
        border: border,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isCenterFinish)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 3.5,
                vertical: 4.0,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'FINISH',
                  style: ClayText.badge.copyWith(
                    color: ClayColors.navy,
                    fontWeight: FontWeight.w800,
                    fontSize: 10,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
          if (isValidMoveTarget && playersAtCell.isEmpty)
            Container(
              width: cellSize * 0.30,
              height: cellSize * 0.30,
              decoration: BoxDecoration(
                color: ClayColors.mintDeep.withValues(alpha: 0.85),
                shape: BoxShape.circle,
              ),
            ),
          if (playersAtCell.isNotEmpty)
            BarricadePawnWidget(
              playerIndex: playersAtCell.first.index,
              size: (cellSize * 0.66).clamp(13.0, 30.0),
              isActiveTurn: playersAtCell.first.index == currentTurnIndex,
            ),
        ],
      ),
    );

    if (onTap == null) {
      return IgnorePointer(child: cellContent);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: cellContent,
    );
  }
}
