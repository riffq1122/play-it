import 'dart:collection';

import '../models/barricade_models.dart';

/// Kumpulan logika murni permainan Barricade (gerakan pion, lompatan lawan,
/// deteksi tabrakan garis, dan algoritma BFS anti-kurung total).
abstract final class BarricadeLogic {
  static const int boardSize = 9;
  static const GridCoord finishCoord = GridCoord.center;

  static const List<(int, int)> _orthogonalDirs = [
    (-1, 0), // Atas
    (1, 0), // Bawah
    (0, -1), // Kiri
    (0, 1), // Kanan
  ];

  /// Mengecek apakah langkah 1 petak orthogonal dari [from] ke [to] terhalang oleh salah satu [walls].
  static bool isEdgeBlocked(
    GridCoord from,
    GridCoord to,
    Iterable<BarricadeWall> walls,
  ) {
    final dr = to.row - from.row;
    final dc = to.col - from.col;

    if (dr.abs() + dc.abs() != 1) return true;

    if (dr != 0) {
      // Gerakan vertikal antara baris topRow dan topRow + 1 pada kolom col.
      final topRow = dr > 0 ? from.row : to.row;
      final col = from.col;
      for (final w in walls) {
        if (w.orientation == BarricadeOrientation.horizontal &&
            w.anchorRow == topRow &&
            (w.anchorCol == col || w.anchorCol == col - 1)) {
          return true;
        }
      }
      return false;
    } else {
      // Gerakan horizontal antara kolom leftCol dan leftCol + 1 pada baris row.
      final leftCol = dc > 0 ? from.col : to.col;
      final row = from.row;
      for (final w in walls) {
        if (w.orientation == BarricadeOrientation.vertical &&
            w.anchorCol == leftCol &&
            (w.anchorRow == row || w.anchorRow == row - 1)) {
          return true;
        }
      }
      return false;
    }
  }

  /// Mengecek apakah dua garis barikade saling menumpuk (sebagian/penuh) atau saling menyilang.
  static bool doWallsConflict(BarricadeWall a, BarricadeWall b) {
    if (a.orientation == b.orientation) {
      if (a.orientation == BarricadeOrientation.horizontal) {
        return a.anchorRow == b.anchorRow &&
            (a.anchorCol - b.anchorCol).abs() <= 1;
      } else {
        return a.anchorCol == b.anchorCol &&
            (a.anchorRow - b.anchorRow).abs() <= 1;
      }
    } else {
      // Berbeda orientasi: menyilang tepat di titik tengah yang sama.
      return a.anchorRow == b.anchorRow && a.anchorCol == b.anchorCol;
    }
  }

  /// Mengembalikan daftar petak valid yang dapat dituju oleh pion pemain ke-[playerIndex].
  /// Mendukung gerakan 1 langkah orthogonal serta melompati pion lawan yang berhadapan langsung
  /// jika petak di belakang lawan tidak terhalang garis barikade.
  static List<GridCoord> getValidPawnMoves({
    required int playerIndex,
    required List<BarricadePlayer> players,
    required List<BarricadeWall> walls,
  }) {
    if (playerIndex < 0 || playerIndex >= players.length) return const [];
    final currentPos = players[playerIndex].position;
    final moves = <GridCoord>[];

    bool isOccupiedByOther(GridCoord coord) {
      for (var i = 0; i < players.length; i++) {
        if (i == playerIndex) continue;
        if (players[i].position == coord) return true;
      }
      return false;
    }

    for (final (dr, dc) in _orthogonalDirs) {
      final adjacent = GridCoord(currentPos.row + dr, currentPos.col + dc);
      if (!adjacent.isInBounds) continue;
      if (isEdgeBlocked(currentPos, adjacent, walls)) continue;

      if (!isOccupiedByOther(adjacent)) {
        moves.add(adjacent);
      } else {
        // Ada pion lawan tepat di depan: cek apakah bisa melompat lurus ke belakang lawan.
        final jumpCoord = GridCoord(adjacent.row + dr, adjacent.col + dc);
        if (jumpCoord.isInBounds &&
            !isEdgeBlocked(adjacent, jumpCoord, walls) &&
            (!isOccupiedByOther(jumpCoord) || jumpCoord == finishCoord)) {
          moves.add(jumpCoord);
        }
      }
    }

    return moves;
  }

  /// Algoritma Breadth-First Search (BFS) untuk memastikan masih ada minimal 1 jalur terbuka
  /// dari posisi [start] menuju petak tujuan TENGAH `(4, 4)`.
  static bool hasPathToCenter(
    GridCoord start,
    Iterable<BarricadeWall> walls,
  ) {
    if (start == finishCoord) return true;

    final visited = <GridCoord>{start};
    final queue = Queue<GridCoord>()..add(start);

    while (queue.isNotEmpty) {
      final current = queue.removeFirst();
      for (final (dr, dc) in _orthogonalDirs) {
        final next = GridCoord(current.row + dr, current.col + dc);
        if (!next.isInBounds || visited.contains(next)) continue;
        if (isEdgeBlocked(current, next, walls)) continue;
        if (next == finishCoord) return true;
        visited.add(next);
        queue.add(next);
      }
    }

    return false;
  }

  /// Memvalidasi apakah pemasangan garis [candidate] sah menurut aturan Barricade:
  /// 1. Stok garis pemain masih tersedia (> 0).
  /// 2. Berada di dalam batas sela grid 9x9 (`0..7`).
  /// 3. Tidak menumpuk atau menyilang garis lain yang sudah terpasang.
  /// 4. Tidak menutup total jalur pemain mana pun menuju petak TENGAH `(4, 4)` (BFS).
  static WallValidationResult validateWallPlacement({
    required BarricadeWall candidate,
    required List<BarricadePlayer> players,
    required List<BarricadeWall> existingWalls,
    required int currentPlayerWallsRemaining,
  }) {
    if (currentPlayerWallsRemaining <= 0) {
      return const WallValidationResult(
        isValid: false,
        errorMessage: 'Stok garis barikade kamu sudah habis!',
      );
    }

    if (!candidate.isInBounds) {
      return const WallValidationResult(
        isValid: false,
        errorMessage: 'Posisi garis keluar dari batas papan!',
      );
    }

    for (final existing in existingWalls) {
      if (doWallsConflict(candidate, existing)) {
        return const WallValidationResult(
          isValid: false,
          errorMessage: 'Garis tidak boleh menumpuk atau menyilang garis lain!',
        );
      }
    }

    final simulatedWalls = <BarricadeWall>[...existingWalls, candidate];
    for (final player in players) {
      if (!hasPathToCenter(player.position, simulatedWalls)) {
        return const WallValidationResult(
          isValid: false,
          errorMessage: 'Jalur ke FINISH tidak boleh tertutup total!',
        );
      }
    }

    return WallValidationResult.valid;
  }
}

