import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/strings/ludo_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../logic/ludo_logic.dart';
import '../models/ludo_board_data.dart';
import '../models/ludo_models.dart';
import 'ludo_color_theme.dart';
import 'ludo_token_piece.dart';

/// Komponen tampilan papan Ludo 15x15 responsif bergaya matte bone-white:
/// - 4 markas sudut 6x6 bermotif jam pasir diagonal (segitiga atas & bawah berwarna).
/// - 4 jalur lengan 3x6 dengan lajur akhir 5 petak menyatu ke segitiga rumah tengah 3x3.
/// - 4 petak awal berwarna dengan panah arah putih dan 4 petak bintang aman berwarna.
/// - Garis aksen tepi papan, dipadukan dengan interaksi bidak & animasi `LudoBoardData`.
class LudoBoard extends StatelessWidget {
  const LudoBoard({
    super.key,
    required this.state,
    required this.validTokenIds,
    required this.onTokenTap,
    this.moveStepDuration = const Duration(milliseconds: 170),
    this.captureReturnStepDuration = const Duration(milliseconds: 45),
    this.captureReturnYardDuration = const Duration(milliseconds: 180),
  });

  final LudoGameState state;
  final Set<String> validTokenIds;
  final ValueChanged<String> onTokenTap;
  final Duration moveStepDuration;
  final Duration captureReturnStepDuration;
  final Duration captureReturnYardDuration;

  /// Rasio margin bingkai luar terhadap lebar papan dalam.
  static const double _outerMarginRatio = 0.022;

  /// Palet permukaan papan bergaya matte bone-white.
  static const Color _boardSurface = Color(0xFFF9F6EE);
  static const Color _boardOuterRim = Color(0xFFEAE4D7);
  static const Color _boardLine = Color(0xFF473E3A);
  static const Color _arrowColor = Color(0xFFFFFCF7);

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    // Kelompokkan bidak berdasarkan petak agar tumpukan / blokade tergambar rapi.
    // Bidak yang sedang melangkah/mundur dipisahkan agar bidak diam yang dilewati
    // tidak ikut berubah ukuran atau bergeser selama animasi berlangsung.
    final isAnimatingMove =
        state.phase == LudoPhase.animating && state.movingTokenId != null;
    final groupedTokens = <String, List<LudoToken>>{};
    for (final token in state.tokens) {
      final String key;
      if (isAnimatingMove && token.id == state.movingTokenId) {
        key = 'MOVING_${token.id}';
      } else if (token.isInYard) {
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

    return AspectRatio(
      aspectRatio: 1.0,
      child: ClaySurface(
        color: _boardOuterRim,
        shadowColor: ClayColors.navy,
        radius: ClayRadius.lg,
        padding: const EdgeInsets.all(ClaySpace.s4),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final boardSide = constraints.maxWidth;
            final margin = boardSide * _outerMarginRatio;
            final gridSide = boardSide - (margin * 2);
            final cellSize = gridSide / LudoBoardData.gridSize;

            return Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                // 1. Lapisan papan statis matte bone-white ter-cache oleh RepaintBoundary
                ClipRRect(
                  borderRadius: BorderRadius.circular(ClayRadius.md),
                  child: const RepaintBoundary(
                    child: CustomPaint(
                      isComplex: true,
                      willChange: false,
                      painter: _LudoBoardPainter(
                        outerMarginRatio: _outerMarginRatio,
                      ),
                    ),
                  ),
                ),

                // 2. Lapisan bidak interaktif dipisahkan oleh RepaintBoundary tersendiri
                // agar animasi lompat 60fps tidak memicu repaint ClaySurface (2 BoxShadow blur)
                // di bingkai luar papan.
                Positioned.fill(
                  child: RepaintBoundary(
                    child: Stack(
                      fit: StackFit.expand,
                      clipBehavior: Clip.none,
                      children: _buildAllTokenWidgets(
                        groupedTokens: groupedTokens,
                        margin: margin,
                        cellSize: cellSize,
                        reduceMotion: reduceMotion,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildAllTokenWidgets({
    required Map<String, List<LudoToken>> groupedTokens,
    required double margin,
    required double cellSize,
    required bool reduceMotion,
  }) {
    final entries = <_TokenRenderEntry>[];

    for (final group in groupedTokens.values) {
      final count = group.length;
      final isMultiToken = count >= 2;

      final colorCounts = <LudoColor, int>{};
      for (final t in group) {
        if (t.isOnTrack) {
          colorCounts[t.color] = (colorCounts[t.color] ?? 0) + 1;
        }
      }
      final hasBlockade = colorCounts.values.any((c) => c >= 2);

      // Urutkan konsisten berdasarkan warna lalu nomor bidak agar saat berkumpul
      // di satu petak tampak rapi per warna dan tidak bertumpuk.
      final sortedGroup = List<LudoToken>.from(group)
        ..sort((a, b) {
          final colorCmp = a.color.index.compareTo(b.color.index);
          if (colorCmp != 0) return colorCmp;
          return a.index.compareTo(b.index);
        });

      for (var i = 0; i < sortedGroup.length; i++) {
        final token = sortedGroup[i];
        final isValid = validTokenIds.contains(token.id);
        final isMoving = state.movingTokenId == token.id;
        final (centerRow, centerCol) = LudoBoardData.tokenBoardPosition(token);

        final (dx, dy, tokenDiameter, tipLift) = _resolveTokenSlotLayout(
          token: token,
          slotIndex: i,
          groupCount: count,
          cellSize: cellSize,
        );

        // Gunakan ukuran area sentuh proporsional terhadap ukuran bidak (tanpa bergantung
        // pada isValid) agar perubahan isValid tidak memicu animasi geser palsu,
        // namun bidak kecil di dalam kisi multi-bidak tetap mudah diketuk satu per satu.
        final hitBoxSize = count > 1
            ? math.max(tokenDiameter * 0.95, cellSize * 0.34)
            : math.max(tokenDiameter, cellSize * 1.45);

        final left = margin + (centerCol * cellSize) + dx - (hitBoxSize / 2);
        final top =
            margin + (centerRow * cellSize) + dy - (hitBoxSize / 2) - tipLift;

        final zPriority = isMoving ? 2 : (isValid ? 1 : 0);

        entries.add(
          _TokenRenderEntry(
            token: token,
            targetOffset: Offset(left, top),
            hitBoxSize: hitBoxSize,
            tokenDiameter: tokenDiameter,
            isValid: isValid,
            isMoving: isMoving,
            isMultiToken: isMultiToken,
            isBlockade: hasBlockade && (colorCounts[token.color] ?? 0) >= 2,
            zPriority: zPriority,
            stackOrder: i,
          ),
        );
      }
    }

    // Bidak bergerak selalu di lapisan paling atas, diikuti bidak valid,
    // lalu urutan tumpukan (belakang/kiri ke depan/kanan) agar overlapping stack rapi.
    entries.sort((a, b) {
      final cmp = a.zPriority.compareTo(b.zPriority);
      if (cmp != 0) return cmp;
      final stackCmp = a.stackOrder.compareTo(b.stackOrder);
      if (stackCmp != 0) return stackCmp;
      return a.token.id.compareTo(b.token.id);
    });

    return [
      for (final entry in entries)
        Positioned.fill(
          key: ValueKey('token_layer_${entry.token.id}'),
          child: Align(
            alignment: Alignment.topLeft,
            child: _AnimatedBoardToken(
              token: entry.token,
              targetOffset: entry.targetOffset,
              hitBoxSize: entry.hitBoxSize,
              tokenDiameter: entry.tokenDiameter,
              cellSize: cellSize,
              isValid: entry.isValid,
              isMoving: entry.isMoving,
              isMultiToken: entry.isMultiToken,
              isBlockade: entry.isBlockade,
              reduceMotion: reduceMotion,
              moveStepDuration: moveStepDuration,
              captureReturnStepDuration: captureReturnStepDuration,
              captureReturnYardDuration: captureReturnYardDuration,
              onTap: entry.isValid ? () => onTokenTap(entry.token.id) : null,
            ),
          ),
        ),
    ];
  }

  /// Menghitung posisi `(dx, dy)`, `tokenDiameter`, dan `tipLift` menggunakan
  /// metode **Overlapping Stack** (tumpukan bertingkat sebagian seperti kartu/avatar):
  /// - Bidak tunggal berdiri proporsional dengan ujung bawah tepat di tengah petak.
  /// - Saat 2..16 bidak berkumpul di satu petak, bidak disusun saling menumpuk sebagian
  ///   (overlapping stack) agar menghemat ruang namun ukuran bidak tetap besar dan
  ///   setiap warna/kepala bidak tetap terlihat jelas di dalam garis petak.
  /// - Saat berada di segitiga finish, bidak juga menggunakan overlapping stack rapat
  ///   di tengah segitiga warna masing-masing tanpa keluar garis.
  static (double, double, double, double) _resolveTokenSlotLayout({
    required LudoToken token,
    required int slotIndex,
    required int groupCount,
    required double cellSize,
  }) {
    if (token.isInYard) {
      return (0.0, 0.0, cellSize * 1.36, 0.0);
    }

    if (token.isFinished) {
      final isHorizontalBase =
          token.color == LudoColor.red || token.color == LudoColor.yellow;
      final diameter = groupCount <= 1
          ? cellSize * 0.66
          : (isHorizontalBase ? cellSize * 0.58 : cellSize * 0.56);
      final tipLift = diameter * 0.06;

      if (groupCount <= 1) {
        final singleShift = switch (token.color) {
          LudoColor.red => (0.0, -0.05 * cellSize),
          LudoColor.yellow => (0.0, 0.05 * cellSize),
          LudoColor.blue => (-0.05 * cellSize, 0.0),
          LudoColor.green => (0.05 * cellSize, 0.0),
        };
        return (singleShift.$1, singleShift.$2, diameter, tipLift);
      }

      // Overlapping stack rapat sejajar alas segitiga finish (~50% overlap)
      final overlapStep = isHorizontalBase ? 0.19 : 0.20;
      final lineOffset = (slotIndex - (groupCount - 1) / 2.0) * overlapStep;

      return switch (token.color) {
        LudoColor.red => (
          lineOffset * cellSize,
          -0.06 * cellSize,
          diameter,
          tipLift,
        ),
        LudoColor.yellow => (
          lineOffset * cellSize,
          0.08 * cellSize,
          diameter,
          tipLift,
        ),
        LudoColor.blue => (
          -0.14 * cellSize,
          lineOffset * cellSize,
          diameter,
          tipLift,
        ),
        LudoColor.green => (
          0.14 * cellSize,
          lineOffset * cellSize,
          diameter,
          tipLift,
        ),
      };
    }

    if (groupCount <= 1) {
      final diameter = cellSize * 1.26;
      return (0.0, 0.0, diameter, diameter * 0.36);
    }

    // 2..4 bidak: satu baris overlapping stack horizontal dengan sedikit efek berjenjang
    if (groupCount <= 4) {
      final (diameterRatio, stepX) = switch (groupCount) {
        2 => (0.86, 0.28),
        3 => (0.78, 0.20),
        _ => (0.72, 0.15),
      };
      final centered = slotIndex - (groupCount - 1) / 2.0;
      final ox = centered * stepX;
      final oy = centered * 0.02;
      final diameter = cellSize * diameterRatio;
      return (ox * cellSize, oy * cellSize, diameter, diameter * 0.09);
    }

    // 5..16 bidak: baris-baris overlapping stack bertingkat (shingled stack, maks 4 per baris)
    const cols = 4;
    final rows = (groupCount + cols - 1) ~/ cols;
    final (diameterRatio, stepX, stepY) = switch (rows) {
      2 => (0.58, 0.165, 0.25),
      3 => (0.50, 0.175, 0.18),
      _ => (0.44, 0.185, 0.145),
    };

    final rIdx = slotIndex ~/ cols;
    final cIdx = slotIndex % cols;
    final itemsInRow =
        (rIdx == rows - 1) ? (groupCount - rIdx * cols) : cols;

    final ox = (cIdx - (itemsInRow - 1) / 2.0) * stepX;
    final oy = (rIdx - (rows - 1) / 2.0) * stepY;
    final diameter = cellSize * diameterRatio;

    return (ox * cellSize, oy * cellSize, diameter, diameter * 0.06);
  }
}

class _TokenRenderEntry {
  const _TokenRenderEntry({
    required this.token,
    required this.targetOffset,
    required this.hitBoxSize,
    required this.tokenDiameter,
    required this.isValid,
    required this.isMoving,
    required this.isMultiToken,
    required this.isBlockade,
    required this.zPriority,
    required this.stackOrder,
  });

  final LudoToken token;
  final Offset targetOffset;
  final double hitBoxSize;
  final double tokenDiameter;
  final bool isValid;
  final bool isMoving;
  final bool isMultiToken;
  final bool isBlockade;
  final int zPriority;
  final int stackOrder;
}

class _LudoBoardPainter extends CustomPainter {
  const _LudoBoardPainter({required this.outerMarginRatio});

  final double outerMarginRatio;

  /// Pemetaan warna bintang aman di tiap lengan (mengikuti `LudoBoardData.starSafeSquares`).
  static const Map<int, LudoColor> _starColors = {
    8: LudoColor.green,
    21: LudoColor.yellow,
    34: LudoColor.blue,
    47: LudoColor.red,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final margin = side * outerMarginRatio;
    final gridRect = Rect.fromLTWH(
      margin,
      margin,
      side - (margin * 2),
      side - (margin * 2),
    );
    final cellSize = gridRect.width / LudoBoardData.gridSize;
    final strokeW = (cellSize * 0.042).clamp(0.75, 1.35);

    // 1. Latar dasar papan matte bone-white
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = LudoBoard._boardSurface,
    );

    // 2. Aksen garis warna tipis di tepi bingkai luar papan
    _paintOuterEdgeAccents(canvas, size, margin);

    final linePaint = Paint()
      ..color = LudoBoard._boardLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW;

    // 3. Warnai petak start (panah) & 5 petak lajur akhir (home column) keempat warna
    for (final entry in LudoBoardData.startSquareOwners.entries) {
      final (r, c) = LudoBoardData.sharedTrackCoordinates[entry.key];
      canvas.drawRect(
        _cellRect(gridRect, cellSize, r, c),
        Paint()..color = entry.value.primaryColor,
      );
    }
    for (final entry in LudoBoardData.homeColumns.entries) {
      final fillPaint = Paint()..color = entry.key.primaryColor;
      for (final (r, c) in entry.value) {
        canvas.drawRect(_cellRect(gridRect, cellSize, r, c), fillPaint);
      }
    }

    // 4. Garis grid untuk keempat lengan jalur (3x6 masing-masing)
    _paintArmGrid(
      canvas,
      gridRect,
      cellSize,
      linePaint,
      startRow: 0,
      rows: 6,
      startCol: 6,
      cols: 3,
    );
    _paintArmGrid(
      canvas,
      gridRect,
      cellSize,
      linePaint,
      startRow: 9,
      rows: 6,
      startCol: 6,
      cols: 3,
    );
    _paintArmGrid(
      canvas,
      gridRect,
      cellSize,
      linePaint,
      startRow: 6,
      rows: 3,
      startCol: 0,
      cols: 6,
    );
    _paintArmGrid(
      canvas,
      gridRect,
      cellSize,
      linePaint,
      startRow: 6,
      rows: 3,
      startCol: 9,
      cols: 6,
    );

    // 5. Empat markas sudut 6x6 dengan motif jam pasir diagonal
    for (final entry in LudoBoardData.yardOrigins.entries) {
      final (startRow, startCol) = entry.value;
      _paintCornerBase(
        canvas,
        gridRect,
        cellSize,
        startRow,
        startCol,
        entry.key,
        linePaint,
      );
    }

    // 6. Kotak rumah tengah 3x3 dibagi 4 segitiga warna menyatu ke masing-masing home column
    _paintCenterFinish(canvas, gridRect, cellSize, linePaint);

    // 7. Ikon panah putih di 4 petak start & ikon bintang 5 sudut berwarna di 4 petak aman
    for (final entry in LudoBoardData.startSquareArrows.entries) {
      final (r, c) = LudoBoardData.sharedTrackCoordinates[entry.key];
      _paintStartArrow(
        canvas,
        _cellRect(gridRect, cellSize, r, c),
        entry.value,
      );
    }
    for (final starAbs in LudoBoardData.starSafeSquares) {
      final (r, c) = LudoBoardData.sharedTrackCoordinates[starAbs];
      final starColor =
          _starColors[starAbs]?.primaryColor ?? LudoBoard._boardLine;
      _paintStar(canvas, _cellRect(gridRect, cellSize, r, c), starColor);
    }

    // 8. Garis tepi terluar grid 15x15 agar tegas dan presisi
    final outerBorderPaint = Paint()
      ..color = LudoBoard._boardLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW * 1.15;
    canvas.drawRect(gridRect, outerBorderPaint);
  }

  Rect _cellRect(Rect gridRect, double cellSize, int row, int col) {
    return Rect.fromLTWH(
      gridRect.left + (col * cellSize),
      gridRect.top + (row * cellSize),
      cellSize,
      cellSize,
    );
  }

  void _paintArmGrid(
    Canvas canvas,
    Rect gridRect,
    double cellSize,
    Paint linePaint, {
    required int startRow,
    required int rows,
    required int startCol,
    required int cols,
  }) {
    final left = gridRect.left + (startCol * cellSize);
    final top = gridRect.top + (startRow * cellSize);
    final width = cols * cellSize;
    final height = rows * cellSize;

    for (var c = 0; c <= cols; c++) {
      final x = left + (c * cellSize);
      canvas.drawLine(Offset(x, top), Offset(x, top + height), linePaint);
    }
    for (var r = 0; r <= rows; r++) {
      final y = top + (r * cellSize);
      canvas.drawLine(Offset(left, y), Offset(left + width, y), linePaint);
    }
  }

  void _paintCornerBase(
    Canvas canvas,
    Rect gridRect,
    double cellSize,
    int startRow,
    int startCol,
    LudoColor color,
    Paint linePaint,
  ) {
    final baseRect = Rect.fromLTWH(
      gridRect.left + (startCol * cellSize),
      gridRect.top + (startRow * cellSize),
      LudoBoardData.yardSpan * cellSize,
      LudoBoardData.yardSpan * cellSize,
    );

    // Latar bone-white penuh untuk kotak 6x6 agar ada jarak bingkai bersih dari jalur
    canvas.drawRect(baseRect, Paint()..color = LudoBoard._boardSurface);

    // Bingkai dalam motif jam pasir diagonal
    final inset = cellSize * 0.28;
    final inner = baseRect.deflate(inset);
    final center = inner.center;
    final colorPaint = Paint()..color = color.primaryColor;

    // Segitiga atas (berwarna)
    final topTriangle = Path()
      ..moveTo(inner.left, inner.top)
      ..lineTo(inner.right, inner.top)
      ..lineTo(center.dx, center.dy)
      ..close();
    canvas.drawPath(topTriangle, colorPaint);

    // Segitiga bawah (berwarna)
    final bottomTriangle = Path()
      ..moveTo(inner.left, inner.bottom)
      ..lineTo(inner.right, inner.bottom)
      ..lineTo(center.dx, center.dy)
      ..close();
    canvas.drawPath(bottomTriangle, colorPaint);

    // Garis tepi kotak motif jam pasir
    canvas.drawRect(inner, linePaint);

    // Lingkaran penanda slot tipis untuk keempat posisi pion di markas
    final slots = LudoBoardData.yardSlotCenters(color);
    final slotRadius = cellSize * 0.50;
    for (var i = 0; i < slots.length; i++) {
      final (slotRow, slotCol) = slots[i];
      final slotCenter = Offset(
        gridRect.left + (slotCol * cellSize),
        gridRect.top + (slotRow * cellSize),
      );
      // Slot indeks 0 & 2 berada di segitiga berwarna -> ring bone-white lembut
      // Slot indeks 1 & 3 berada di segitiga bone-white -> ring warna pemain lembut
      final isOnColoredTriangle = i == 0 || i == 2;
      final ringPaint = Paint()
        ..color = isOnColoredTriangle
            ? LudoBoard._boardSurface.withValues(alpha: 0.48)
            : color.primaryColor.withValues(alpha: 0.26)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (cellSize * 0.055).clamp(0.9, 1.8);
      canvas.drawCircle(slotCenter, slotRadius, ringPaint);
    }
  }

  void _paintCenterFinish(
    Canvas canvas,
    Rect gridRect,
    double cellSize,
    Paint linePaint,
  ) {
    final centerRect = Rect.fromLTWH(
      gridRect.left + (6 * cellSize),
      gridRect.top + (6 * cellSize),
      3 * cellSize,
      3 * cellSize,
    );
    final center = centerRect.center;

    // Segitiga Kiri (Biru) — menyatu dengan home column lengan kiri
    final leftTri = Path()
      ..moveTo(centerRect.left, centerRect.top)
      ..lineTo(center.dx, center.dy)
      ..lineTo(centerRect.left, centerRect.bottom)
      ..close();
    canvas.drawPath(leftTri, Paint()..color = LudoColor.blue.primaryColor);

    // Segitiga Atas (Merah) — menyatu dengan home column lengan atas
    final topTri = Path()
      ..moveTo(centerRect.left, centerRect.top)
      ..lineTo(centerRect.right, centerRect.top)
      ..lineTo(center.dx, center.dy)
      ..close();
    canvas.drawPath(topTri, Paint()..color = LudoColor.red.primaryColor);

    // Segitiga Kanan (Hijau) — menyatu dengan home column lengan kanan
    final rightTri = Path()
      ..moveTo(centerRect.right, centerRect.top)
      ..lineTo(centerRect.right, centerRect.bottom)
      ..lineTo(center.dx, center.dy)
      ..close();
    canvas.drawPath(rightTri, Paint()..color = LudoColor.green.primaryColor);

    // Segitiga Bawah (Kuning) — menyatu dengan home column lengan bawah
    final bottomTri = Path()
      ..moveTo(centerRect.left, centerRect.bottom)
      ..lineTo(center.dx, center.dy)
      ..lineTo(centerRect.right, centerRect.bottom)
      ..close();
    canvas.drawPath(bottomTri, Paint()..color = LudoColor.yellow.primaryColor);

    // Garis diagonal & tepi kotak tengah
    canvas.drawLine(centerRect.topLeft, centerRect.bottomRight, linePaint);
    canvas.drawLine(centerRect.topRight, centerRect.bottomLeft, linePaint);
    canvas.drawRect(centerRect, linePaint);
  }

  void _paintStartArrow(
    Canvas canvas,
    Rect cellRect,
    LudoArrowDirection direction,
  ) {
    final angle = switch (direction) {
      LudoArrowDirection.right => 0.0,
      LudoArrowDirection.down => math.pi / 2,
      LudoArrowDirection.left => math.pi,
      LudoArrowDirection.up => -math.pi / 2,
    };

    final arrowPaint = Paint()
      ..color = LudoBoard._arrowColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = (cellRect.width * 0.11).clamp(1.4, 2.8)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final r = cellRect.width * 0.27;
    canvas.save();
    canvas.translate(cellRect.center.dx, cellRect.center.dy);
    canvas.rotate(angle);

    canvas.drawLine(Offset(-r, 0), Offset(r, 0), arrowPaint);
    final head = Path()
      ..moveTo(r * 0.25, -r * 0.68)
      ..lineTo(r, 0)
      ..lineTo(r * 0.25, r * 0.68);
    canvas.drawPath(head, arrowPaint);

    canvas.restore();
  }

  void _paintStar(Canvas canvas, Rect cellRect, Color starColor) {
    final center = cellRect.center;
    final outerRadius = cellRect.width * 0.34;
    final innerRadius = cellRect.width * 0.155;
    const points = 5;

    final path = Path();
    for (var i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final angle = -math.pi / 2 + (i * math.pi / points);
      final x = center.dx + (math.cos(angle) * radius);
      final y = center.dy + (math.sin(angle) * radius);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, Paint()..color = starColor);
  }

  /// Menggambar aksen strip warna dekoratif tipis di sisi terluar bingkai papan.
  void _paintOuterEdgeAccents(Canvas canvas, Size size, double margin) {
    final side = size.shortestSide;
    final thickness = (margin * 0.30).clamp(2.0, 4.5);
    final segLen = side * 0.085;
    final positions = [0.11, 0.455, 0.80];

    // Sisi atas: aksen Biru (kiri-atas) & Merah (kanan-atas)
    for (var i = 0; i < positions.length; i++) {
      final color = i == 0
          ? LudoColor.blue.primaryColor
          : LudoColor.red.primaryColor;
      canvas.drawRect(
        Rect.fromLTWH(side * positions[i], 0, segLen, thickness),
        Paint()..color = color.withValues(alpha: 0.85),
      );
    }
    // Sisi kanan: aksen Merah (kanan-atas) & Hijau (kanan-bawah)
    for (var i = 0; i < positions.length; i++) {
      final color = i == 0
          ? LudoColor.red.primaryColor
          : LudoColor.green.primaryColor;
      canvas.drawRect(
        Rect.fromLTWH(side - thickness, side * positions[i], thickness, segLen),
        Paint()..color = color.withValues(alpha: 0.85),
      );
    }
    // Sisi bawah: aksen Kuning (kiri-bawah) & Hijau (kanan-bawah)
    for (var i = 0; i < positions.length; i++) {
      final color = i == 2
          ? LudoColor.green.primaryColor
          : LudoColor.yellow.primaryColor;
      canvas.drawRect(
        Rect.fromLTWH(side * positions[i], side - thickness, segLen, thickness),
        Paint()..color = color.withValues(alpha: 0.85),
      );
    }
    // Sisi kiri: aksen Biru (kiri-atas) & Kuning (kiri-bawah)
    for (var i = 0; i < positions.length; i++) {
      final color = i == 2
          ? LudoColor.yellow.primaryColor
          : LudoColor.blue.primaryColor;
      canvas.drawRect(
        Rect.fromLTWH(0, side * positions[i], thickness, segLen),
        Paint()..color = color.withValues(alpha: 0.85),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LudoBoardPainter oldDelegate) =>
      oldDelegate.outerMarginRatio != outerMarginRatio;
}

/// Komponen animasi bidak teroptimasi menggunakan satu [AnimationController]
/// yang dapat digunakan ulang (tanpa re-alokasi per langkah) dan [Transform.translate]
/// agar pergerakan bidak diproses langsung oleh GPU tanpa memicu relayout [Stack].
class _AnimatedBoardToken extends StatefulWidget {
  const _AnimatedBoardToken({
    required this.token,
    required this.targetOffset,
    required this.hitBoxSize,
    required this.tokenDiameter,
    required this.cellSize,
    required this.isValid,
    required this.isMoving,
    required this.isMultiToken,
    required this.isBlockade,
    required this.reduceMotion,
    required this.moveStepDuration,
    required this.captureReturnStepDuration,
    required this.captureReturnYardDuration,
    required this.onTap,
  });

  final LudoToken token;
  final Offset targetOffset;
  final double hitBoxSize;
  final double tokenDiameter;
  final double cellSize;
  final bool isValid;
  final bool isMoving;
  final bool isMultiToken;
  final bool isBlockade;
  final bool reduceMotion;
  final Duration moveStepDuration;
  final Duration captureReturnStepDuration;
  final Duration captureReturnYardDuration;
  final VoidCallback? onTap;

  @override
  State<_AnimatedBoardToken> createState() => _AnimatedBoardTokenState();
}

class _AnimatedBoardTokenState extends State<_AnimatedBoardToken>
    with TickerProviderStateMixin {
  late final AnimationController _moveController;
  late final AnimationController _starBurstController;
  late final Listenable _combinedAnimation;

  late Offset _fromOffset;
  late Offset _toOffset;
  Curve _moveCurve = Curves.linear;
  double _hopHeight = 0.0;
  bool _isHopping = false;
  Widget? _cachedTokenVisual;

  @override
  void initState() {
    super.initState();
    _fromOffset = widget.targetOffset;
    _toOffset = widget.targetOffset;
    _cachedTokenVisual = _buildTokenVisual();
    _moveController = AnimationController(
      vsync: this,
      duration: widget.moveStepDuration > Duration.zero
          ? widget.moveStepDuration
          : const Duration(milliseconds: 1),
      value: 1.0,
    );
    _starBurstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
      value: 1.0,
    );
    _combinedAnimation = Listenable.merge([
      _moveController,
      _starBurstController,
    ]);
  }

  Offset _currentInterpolatedOffset() {
    final t = _moveCurve.transform(_moveController.value);
    return Offset.lerp(_fromOffset, _toOffset, t)!;
  }

  @override
  void didUpdateWidget(covariant _AnimatedBoardToken oldWidget) {
    super.didUpdateWidget(oldWidget);

    final sizeChanged = (widget.cellSize - oldWidget.cellSize).abs() > 0.01;
    final wasShieldSuppressed = oldWidget.token.isFinished ||
        oldWidget.token.isInHomeColumn ||
        (oldWidget.token.absolutePosition != null &&
            LudoLogic.isSafeSquare(oldWidget.token.absolutePosition!));
    final isNowShieldSuppressed = widget.token.isFinished ||
        widget.token.isInHomeColumn ||
        (widget.token.absolutePosition != null &&
            LudoLogic.isSafeSquare(widget.token.absolutePosition!));
    final visualChanged =
        widget.token.color != oldWidget.token.color ||
        (widget.tokenDiameter - oldWidget.tokenDiameter).abs() > 0.01 ||
        widget.isValid != oldWidget.isValid ||
        widget.isMoving != oldWidget.isMoving ||
        widget.isMultiToken != oldWidget.isMultiToken ||
        widget.isBlockade != oldWidget.isBlockade ||
        wasShieldSuppressed != isNowShieldSuppressed ||
        widget.reduceMotion != oldWidget.reduceMotion;
    if (visualChanged) {
      _cachedTokenVisual = _buildTokenVisual();
    }
    final positionChanged = widget.token.position != oldWidget.token.position;
    final offsetChanged = (widget.targetOffset - _toOffset).distanceSquared > 0.01;

    // Pendaratan pada petak aman (bintang/start) memicu efek kilau cincin emas singkat (finite)
    if (!widget.reduceMotion &&
        oldWidget.isMoving &&
        !widget.isMoving &&
        widget.token.absolutePosition != null &&
        LudoLogic.isSafeSquare(widget.token.absolutePosition!)) {
      _starBurstController.forward(from: 0.0);
    }

    if (widget.reduceMotion ||
        widget.moveStepDuration <= Duration.zero ||
        sizeChanged) {
      _fromOffset = widget.targetOffset;
      _toOffset = widget.targetOffset;
      _hopHeight = 0.0;
      _isHopping = false;
      _moveController.value = 1.0;
      return;
    }

    if (positionChanged || offsetChanged) {
      _fromOffset = _currentInterpolatedOffset();
      _toOffset = widget.targetOffset;

      final isRetreatStep = oldWidget.token.isOnTrack &&
          widget.token.isOnTrack &&
          widget.token.position < oldWidget.token.position;
      final isCapturedReturn =
          oldWidget.token.isOnTrack && widget.token.isInYard;
      final isYardExit =
          oldWidget.token.isInYard && widget.token.isOnTrack;

      if (isRetreatStep) {
        _moveController.duration = widget.captureReturnStepDuration > Duration.zero
            ? widget.captureReturnStepDuration
            : const Duration(milliseconds: 1);
        _moveCurve = Curves.linear;
        _hopHeight = widget.cellSize * 0.14;
        _isHopping = true;
      } else if (isCapturedReturn) {
        _moveController.duration = widget.captureReturnYardDuration > Duration.zero
            ? widget.captureReturnYardDuration
            : const Duration(milliseconds: 180);
        _moveCurve = Curves.easeOutCubic;
        _hopHeight = widget.cellSize * 0.42;
        _isHopping = true;
      } else if (isYardExit) {
        final exitMs = (widget.moveStepDuration.inMilliseconds * 1.25)
            .round()
            .clamp(160, 260);
        _moveController.duration = Duration(milliseconds: exitMs);
        _moveCurve = Curves.easeOutCubic;
        _hopHeight = widget.cellSize * 0.50;
        _isHopping = true;
      } else if (widget.isMoving && positionChanged) {
        _moveController.duration = widget.moveStepDuration;
        // Kecepatan horizontal konstan (linear) dipadukan dengan busur lompatan
        // vertikal sinus agar perpindahan antar kotak mengalir mulus tanpa jeda.
        _moveCurve = Curves.linear;
        _hopHeight = widget.cellSize * 0.34;
        _isHopping = true;
      } else {
        // Pergeseran mikro saat berbagi petak dengan bidak lain (tanpa lompatan)
        _moveController.duration = const Duration(milliseconds: 200);
        _moveCurve = Curves.easeOutCubic;
        _hopHeight = 0.0;
        _isHopping = false;
      }

      _moveController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _moveController.dispose();
    _starBurstController.dispose();
    super.dispose();
  }

  Widget _buildTokenVisual() {
    final token = widget.token;
    final tokenDiameter = widget.tokenDiameter;
    final auraDiameter = tokenDiameter * 1.14;
    final auraPad = (auraDiameter - tokenDiameter) / 2;
    final suppressShield = token.isFinished ||
        token.isInHomeColumn ||
        (token.absolutePosition != null &&
            LudoLogic.isSafeSquare(token.absolutePosition!));

    final Widget tokenPiece = LudoTokenPiece(
      color: token.color,
      size: tokenDiameter,
      isSelectable: widget.isValid,
      isBlockade: widget.isBlockade,
      isHighlighted: widget.isMultiToken,
      isOnSafeSquare: suppressShield,
    );

    final showMultiTokenAura = widget.isMultiToken && !suppressShield;
    final Widget tokenWithAura = showMultiTokenAura
        ? SizedBox(
            width: tokenDiameter,
            height: tokenDiameter,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: -auraPad,
                  top: -auraPad,
                  width: auraDiameter,
                  height: auraDiameter,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: token.color.primaryColor.withValues(alpha: 0.26),
                        border: Border.all(
                          color: widget.isValid
                              ? ClayColors.navy
                              : ClayColors.white,
                          width: 1.8,
                        ),
                      ),
                    ),
                  ),
                ),
                tokenPiece,
              ],
            ),
          )
        : tokenPiece;

    return AnimatedScale(
      scale: widget.isValid ? 1.18 : (widget.isMoving ? 1.06 : 1.0),
      duration: widget.reduceMotion ? Duration.zero : ClayDurations.pressUp,
      curve: Curves.easeOutBack,
      child: tokenWithAura,
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokenVisual = _cachedTokenVisual ??= _buildTokenVisual();
    final showStepHopKey = widget.isMoving &&
        !widget.reduceMotion &&
        widget.moveStepDuration > Duration.zero;

    return AnimatedBuilder(
      animation: _combinedAnimation,
      child: tokenVisual,
      builder: (context, builtVisual) {
        final t = _moveController.value;
        final offset = _currentInterpolatedOffset();
        final isActiveHop = _isHopping && t < 1.0 && _hopHeight > 0.0;
        final hop = isActiveHop ? math.sin(t * math.pi) : 0.0;

        // Squash & stretch clay ringan saat lepas landas dan mendarat
        final stretch = hop * 0.14;
        final squashWave = isActiveHop
            ? math.sin(t * math.pi * 2.0) * (1.0 - hop) * 0.045
            : 0.0;
        final scaleX = 1.0 + stretch - squashWave;
        final scaleY = 1.0 + stretch + squashWave;

        final starT = _starBurstController.value;
        final showStarBurst = starT < 1.0 && !widget.reduceMotion;

        Widget tokenBody = builtVisual!;
        if (isActiveHop || showStepHopKey) {
          final hopStack = Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: IgnorePointer(
                  child: Center(
                    child: CustomPaint(
                      size: Size(
                        widget.tokenDiameter * 0.74,
                        widget.tokenDiameter * 0.22,
                      ),
                      painter: _HopShadowPainter(hop: hop),
                    ),
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(0, -hop * _hopHeight),
                child: Transform(
                  alignment: Alignment.bottomCenter,
                  transform: Matrix4.diagonal3Values(scaleX, scaleY, 1.0),
                  child: builtVisual,
                ),
              ),
            ],
          );

          tokenBody = showStepHopKey
              ? KeyedSubtree(
                  key: ValueKey('hop_${widget.token.id}'),
                  child: hopStack,
                )
              : hopStack;
        }

        if (showStarBurst) {
          final burstCurve = Curves.easeOutCubic.transform(starT);
          tokenBody = Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              IgnorePointer(
                child: CustomPaint(
                  size: Size.square(widget.tokenDiameter * 1.8),
                  painter: _StarBurstRingPainter(progress: burstCurve),
                ),
              ),
              tokenBody,
            ],
          );
        }

        return Transform.translate(
          offset: offset,
          child: SizedBox(
            key: ValueKey('board_token_${widget.token.id}'),
            width: widget.hitBoxSize,
            height: widget.hitBoxSize,
            child: Semantics(
              button: widget.isValid,
              label: LudoStrings.tokenSemanticLabel(widget.token.color.label),
              excludeSemantics: true,
              child: GestureDetector(
                behavior: widget.isValid
                    ? HitTestBehavior.opaque
                    : HitTestBehavior.translucent,
                onTap: widget.onTap,
                child: Center(child: tokenBody),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Painter bayangan pijakan bidak saat melompat tanpa memicu relayout per frame.
class _HopShadowPainter extends CustomPainter {
  const _HopShadowPainter({required this.hop});

  final double hop;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = (1.0 - (hop * 0.35)).clamp(0.55, 1.0);
    final alpha = (0.24 - (hop * 0.12)).clamp(0.06, 0.24);
    final rect = Rect.fromCenter(
      center: Offset(size.width * 0.5, size.height * 0.5),
      width: size.width * scale,
      height: size.height * scale,
    );
    canvas.drawOval(
      rect,
      Paint()..color = ClayColors.navy.withValues(alpha: alpha),
    );
  }

  @override
  bool shouldRepaint(covariant _HopShadowPainter oldDelegate) =>
      oldDelegate.hop != hop;
}

/// Painter cincin kilau emas saat bidak mendarat di petak aman tanpa relayout per frame.
class _StarBurstRingPainter extends CustomPainter {
  const _StarBurstRingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = (1.0 - progress).clamp(0.0, 1.0);
    if (alpha <= 0.001) return;
    final maxRadius = size.shortestSide * 0.5;
    final radius = maxRadius * (0.47 + progress * 0.53);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5 * (1.0 - progress * 0.5)
      ..color = const Color(0xFFFFC107).withValues(alpha: alpha * 0.85);
    canvas.drawCircle(size.center(Offset.zero), radius, paint);
  }

  @override
  bool shouldRepaint(covariant _StarBurstRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
