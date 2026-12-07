import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/clay_colors.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../models/ludo_board_data.dart';
import '../models/ludo_models.dart';
import 'ludo_color_theme.dart';
import 'ludo_token_piece.dart';

/// Komponen tampilan papan Ludo 15x15 responsif sesuai gambar referensi & `design.md`.
/// Data koordinat jalur, petak aman, dan lajur akhir dipisahkan di `LudoBoardData`.
class LudoBoard extends StatelessWidget {
  const LudoBoard({
    super.key,
    required this.state,
    required this.validTokenIds,
    required this.onTokenTap,
    this.moveStepDuration = const Duration(milliseconds: 170),
  });

  final LudoGameState state;
  final Set<String> validTokenIds;
  final ValueChanged<String> onTokenTap;
  final Duration moveStepDuration;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    // Kelompokkan bidak berdasarkan petak agar tumpukan / blokade tergambar rapi
    final groupedTokens = <String, List<LudoToken>>{};
    for (final token in state.tokens) {
      final String key;
      if (token.isInYard) {
        key = 'YARD_${token.id}';
      } else if (token.isOnTrack) {
        key = 'TRACK_${token.absolutePosition}';
      } else if (token.isInHomeColumn) {
        key = 'HOME_${token.color.name}_${token.position}';
      } else {
        key = 'FINISH_${token.color.name}';
      }
      groupedTokens.putIfAbsent(key, () => <LudoToken>[]).add(token);
    }

    return ClaySurface(
      color: c.surface,
      shadowColor: ClayColors.skyDeep,
      radius: ClayRadius.md,
      padding: const EdgeInsets.all(ClaySpace.s8),
      child: AspectRatio(
        aspectRatio: 1.0,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boardSize = constraints.maxWidth;
            final cellSize = boardSize / LudoBoardData.gridSize;

            return ClipRRect(
              borderRadius: BorderRadius.circular(ClayRadius.sm),
              child: Stack(
                children: [
                  // 1. Papan Ludo (4 kandang, jalur putih 52 petak, lajur akhir, 4 segitiga pusat)
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _LudoBoardPainter(clay: c),
                    ),
                  ),

                  // 2. Penanda bintang pada petak aman bintang (8, 21, 34, 47)
                  for (final starAbs in LudoBoardData.starSafeSquares)
                    _buildStarSafeMarker(starAbs, cellSize, c),

                  // 3. Penanda arah (panah) pada 4 petak start berwarna (0, 13, 26, 39)
                  for (final entry in LudoBoardData.startSquareArrows.entries)
                    _buildStartArrowMarker(entry.key, entry.value, cellSize),

                  // 4. Bidak pemain mengikuti gaya yang dipilih di Setup
                  for (final group in groupedTokens.values)
                    ..._buildTokenGroupWidgets(
                      group: group,
                      cellSize: cellSize,
                      reduceMotion: reduceMotion,
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStarSafeMarker(int absIndex, double cellSize, ClayColors clay) {
    final (row, col) = LudoBoardData.sharedTrackCoordinates[absIndex];
    return Positioned(
      left: col * cellSize,
      top: row * cellSize,
      width: cellSize,
      height: cellSize,
      child: ExcludeSemantics(
        child: Center(
          child: Icon(
            Icons.star_border_rounded,
            size: cellSize * 0.72,
            color: clay.secondaryText.withValues(alpha: 0.75),
          ),
        ),
      ),
    );
  }

  Widget _buildStartArrowMarker(
    int absIndex,
    LudoArrowDirection direction,
    double cellSize,
  ) {
    final (row, col) = LudoBoardData.sharedTrackCoordinates[absIndex];
    final ownerColor = LudoBoardData.startSquareOwners[absIndex]!;
    final iconData = switch (direction) {
      LudoArrowDirection.up => Icons.arrow_upward_rounded,
      LudoArrowDirection.right => Icons.arrow_forward_rounded,
      LudoArrowDirection.down => Icons.arrow_downward_rounded,
      LudoArrowDirection.left => Icons.arrow_back_rounded,
    };

    return Positioned(
      left: col * cellSize,
      top: row * cellSize,
      width: cellSize,
      height: cellSize,
      child: ExcludeSemantics(
        child: Center(
          child: Icon(
            iconData,
            size: cellSize * 0.66,
            color: ownerColor.onPrimaryTextColor,
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTokenGroupWidgets({
    required List<LudoToken> group,
    required double cellSize,
    required bool reduceMotion,
  }) {
    final widgets = <Widget>[];
    final count = group.length;

    final colorCounts = <LudoColor, int>{};
    for (final t in group) {
      if (t.isOnTrack) {
        colorCounts[t.color] = (colorCounts[t.color] ?? 0) + 1;
      }
    }
    final hasBlockade = colorCounts.values.any((c) => c >= 2);

    // Bidak valid atau sedang melangkah diletakkan paling atas
    final sortedGroup = List<LudoToken>.from(group)
      ..sort((a, b) {
        final aPriority =
            (validTokenIds.contains(a.id) || state.movingTokenId == a.id)
                ? 1
                : 0;
        final bPriority =
            (validTokenIds.contains(b.id) || state.movingTokenId == b.id)
                ? 1
                : 0;
        return aPriority.compareTo(bPriority);
      });

    for (var i = 0; i < sortedGroup.length; i++) {
      final token = sortedGroup[i];
      final isValid = validTokenIds.contains(token.id);
      final (centerRow, centerCol) = LudoBoardData.tokenBoardPosition(token);

      double dx = 0;
      double dy = 0;
      if (count > 1) {
        const offsets = [
          (-0.18, -0.18),
          (0.18, -0.18),
          (-0.18, 0.18),
          (0.18, 0.18),
        ];
        final (ox, oy) = offsets[i % offsets.length];
        dx = ox * cellSize;
        dy = oy * cellSize;
      }

      final tokenDiameter = token.isInYard
          ? cellSize * 0.96
          : (count > 1 ? cellSize * 0.72 : cellSize * 0.80);

      // Perbesar area sentuh untuk bidak yang valid tanpa mengubah ukuran visual
      final hitBoxSize = isValid
          ? math.max(tokenDiameter, cellSize * 1.35)
          : tokenDiameter;

      final left = (centerCol * cellSize) + dx - (hitBoxSize / 2);
      final top = (centerRow * cellSize) + dy - (hitBoxSize / 2);

      final isMoving = state.movingTokenId == token.id;
      final Widget tokenVisual = AnimatedScale(
        scale: isValid ? 1.18 : (isMoving ? 1.14 : 1.0),
        duration: reduceMotion ? Duration.zero : ClayDurations.pressUp,
        curve: Curves.easeOutBack,
        child: LudoTokenPiece(
          color: token.color,
          size: tokenDiameter,
          isSelectable: isValid,
          isBlockade: hasBlockade && (colorCounts[token.color] ?? 0) >= 2,
        ),
      );

      widgets.add(
        AnimatedPositioned(
          key: ValueKey('board_token_${token.id}'),
          duration: reduceMotion ? Duration.zero : moveStepDuration,
          curve: Curves.easeInOutCubic,
          left: left,
          top: top,
          width: hitBoxSize,
          height: hitBoxSize,
          child: Semantics(
            button: isValid,
            label: 'Bidak ${token.color.label.toLowerCase()}',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: isValid ? () => onTokenTap(token.id) : null,
              child: Center(child: tokenVisual),
            ),
          ),
        ),
      );
    }

    return widgets;
  }
}

class _LudoBoardPainter extends CustomPainter {
  const _LudoBoardPainter({required this.clay});

  final ClayColors clay;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / LudoBoardData.gridSize;
    final gridBorderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = ClayColors.navy.withValues(alpha: 0.22);

    // 1. Latar dasar putih bersih
    canvas.drawRect(Offset.zero & size, Paint()..color = ClayColors.white);

    // 2. Gambar 4 kandang di sudut (Biru kiri-atas, Merah kanan-atas, Hijau kanan-bawah, Kuning kiri-bawah)
    for (final entry in LudoBoardData.yardOrigins.entries) {
      final (startRow, startCol) = entry.value;
      _drawYard(canvas, startRow, startCol, cell, entry.key, gridBorderPaint);
    }

    // 3. Gambar 52 petak jalur bersama (putih, kecuali 4 petak start berwarna)
    final cellFillPaint = Paint()..style = PaintingStyle.fill;
    for (var abs = 0; abs < LudoBoardData.sharedTrackCoordinates.length; abs++) {
      final (r, c) = LudoBoardData.sharedTrackCoordinates[abs];
      final rect = Rect.fromLTWH(c * cell, r * cell, cell, cell);
      final startOwner = LudoBoardData.startSquareOwners[abs];

      cellFillPaint.color =
          startOwner != null ? startOwner.primaryColor : ClayColors.white;

      canvas.drawRect(rect, cellFillPaint);
      canvas.drawRect(rect, gridBorderPaint);
    }

    // 4. Gambar 4 lajur akhir berwarna menuju tengah
    for (final entry in LudoBoardData.homeColumns.entries) {
      final color = entry.key;
      final homePaint = Paint()..color = color.primaryColor;
      for (final (r, c) in entry.value) {
        final rect = Rect.fromLTWH(c * cell, r * cell, cell, cell);
        canvas.drawRect(rect, homePaint);
        canvas.drawRect(rect, gridBorderPaint);
      }
    }

    // 5. Gambar 4 segitiga berwarna di pusat papan (rows 6..8, cols 6..8)
    _drawCenterTriangles(canvas, cell, gridBorderPaint);

    // 6. Bingkai luar papan
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = ClayColors.navy.withValues(alpha: 0.28),
    );
  }

  void _drawYard(
    Canvas canvas,
    int startRow,
    int startCol,
    double cell,
    LudoColor color,
    Paint borderPaint,
  ) {
    final outerRect = Rect.fromLTWH(
      startCol * cell,
      startRow * cell,
      LudoBoardData.yardSpan * cell,
      LudoBoardData.yardSpan * cell,
    );
    canvas.drawRect(outerRect, Paint()..color = color.primaryColor);
    canvas.drawRect(outerRect, borderPaint);

    // Kotak putih di dalam kandang
    final innerRect = Rect.fromLTWH(
      (startCol + 0.9) * cell,
      (startRow + 0.9) * cell,
      4.2 * cell,
      4.2 * cell,
    );
    final innerRRect = RRect.fromRectAndRadius(
      innerRect,
      Radius.circular(cell * 0.45),
    );
    canvas.drawRRect(innerRRect, Paint()..color = ClayColors.white);
    canvas.drawRRect(innerRRect, borderPaint);

    // 4 posisi lingkaran bidak di dalam kotak putih
    final slotFillPaint = Paint()..color = color.primaryColor;
    for (final (slotRow, slotCol) in LudoBoardData.yardSlotCenters(color)) {
      final center = Offset(slotCol * cell, slotRow * cell);
      canvas.drawCircle(center, cell * 0.52, slotFillPaint);
      canvas.drawCircle(center, cell * 0.52, borderPaint);
    }
  }

  void _drawCenterTriangles(Canvas canvas, double cell, Paint borderPaint) {
    final left = 6 * cell;
    final top = 6 * cell;
    final right = 9 * cell;
    final bottom = 9 * cell;
    final center = Offset(7.5 * cell, 7.5 * cell);

    // Segitiga Atas -> Merah
    final redPath = Path()
      ..moveTo(left, top)
      ..lineTo(right, top)
      ..lineTo(center.dx, center.dy)
      ..close();
    canvas.drawPath(redPath, Paint()..color = LudoColor.red.primaryColor);
    canvas.drawPath(redPath, borderPaint);

    // Segitiga Kanan -> Hijau
    final greenPath = Path()
      ..moveTo(right, top)
      ..lineTo(right, bottom)
      ..lineTo(center.dx, center.dy)
      ..close();
    canvas.drawPath(greenPath, Paint()..color = LudoColor.green.primaryColor);
    canvas.drawPath(greenPath, borderPaint);

    // Segitiga Bawah -> Kuning
    final yellowPath = Path()
      ..moveTo(left, bottom)
      ..lineTo(center.dx, center.dy)
      ..lineTo(right, bottom)
      ..close();
    canvas.drawPath(yellowPath, Paint()..color = LudoColor.yellow.primaryColor);
    canvas.drawPath(yellowPath, borderPaint);

    // Segitiga Kiri -> Biru
    final bluePath = Path()
      ..moveTo(left, top)
      ..lineTo(center.dx, center.dy)
      ..lineTo(left, bottom)
      ..close();
    canvas.drawPath(bluePath, Paint()..color = LudoColor.blue.primaryColor);
    canvas.drawPath(bluePath, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _LudoBoardPainter oldDelegate) => false;
}
