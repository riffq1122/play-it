import 'package:flutter/material.dart';

import '../../../theme/clay_colors.dart';

/// Orientasi pemasangan batang barikade (panjang 2 petak).
enum BarricadeOrientation {
  horizontal,
  vertical,
}

/// Mode aksi pemain pada gilirannya: menggerakkan pion atau memasang garis barikade.
enum BarricadeActionMode {
  movePawn,
  placeWall,
}

/// Jenis tantangan hukuman yang tersedia di akhir permainan Barricade.
enum BarricadePunishmentType {
  tod,
  spinWheel,
}

/// Posisi sisi meja masing-masing pemain mengelilingi papan 9x9.
enum BarricadeSide {
  top, // Pemain 1 (Biru) - rotasi 180 derajat
  bottom, // Pemain 2 (Oranye) - rotasi 0 derajat
  left, // Pemain 3 (Hijau) - rotasi 90 derajat
  right, // Pemain 4 (Merah) - rotasi 270 derajat
}

/// Koordinat petak pada papan 9x9 (baris 0..8, kolom 0..8).
@immutable
class GridCoord {
  const GridCoord(this.row, this.col);

  final int row;
  final int col;

  /// Koordinat petak tujuan ("FINISH") tepat di pusat papan 9x9.
  static const GridCoord center = GridCoord(4, 4);

  bool get isInBounds => row >= 0 && row < 9 && col >= 0 && col < 9;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GridCoord && row == other.row && col == other.col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => '($row, $col)';
}

/// Batang garis barikade sepanjang 2 sisi petak yang dipasang di sela-sela grid.
/// [anchorRow] dan [anchorCol] bernilai 0..7 (titik persimpangan sela grid 9x9).
@immutable
class BarricadeWall {
  const BarricadeWall({
    required this.anchorRow,
    required this.anchorCol,
    required this.orientation,
    required this.ownerIndex,
  });

  final int anchorRow;
  final int anchorCol;
  final BarricadeOrientation orientation;
  final int ownerIndex;

  bool get isInBounds =>
      anchorRow >= 0 && anchorRow <= 7 && anchorCol >= 0 && anchorCol <= 7;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BarricadeWall &&
          anchorRow == other.anchorRow &&
          anchorCol == other.anchorCol &&
          orientation == other.orientation;

  @override
  int get hashCode => Object.hash(anchorRow, anchorCol, orientation);
}

/// Data status masing-masing pemain di papan Barricade.
@immutable
class BarricadePlayer {
  const BarricadePlayer({
    required this.index,
    required this.name,
    required this.position,
    required this.startPosition,
    this.wallsRemaining = maxWalls,
  });

  static const int maxWalls = 7;

  /// Posisi awal di titik tengah masing-masing sisi papan 9x9:
  /// - Pemain 1 (Biru — Atas): (0, 4)
  /// - Pemain 2 (Oranye — Bawah): (8, 4)
  /// - Pemain 3 (Hijau — Kiri): (4, 0)
  /// - Pemain 4 (Merah — Kanan): (4, 8)
  static const List<GridCoord> sideStarts = [
    GridCoord(0, 4),
    GridCoord(8, 4),
    GridCoord(4, 0),
    GridCoord(4, 8),
  ];

  /// Urutan sisi meja sesuai indeks pemain (0..3).
  static const List<BarricadeSide> playerSides = [
    BarricadeSide.top,
    BarricadeSide.bottom,
    BarricadeSide.left,
    BarricadeSide.right,
  ];

  /// Warna resmi dari palet `design.md` sesuai posisi sisi pemain:
  /// - Pemain 1 (Atas): Biru (`ClayColors.player1`)
  /// - Pemain 2 (Bawah): Oranye/Kuning (`ClayColors.player2`)
  /// - Pemain 3 (Kiri): Hijau (`ClayColors.player4`)
  /// - Pemain 4 (Kanan): Merah (`ClayColors.player3`)
  static const List<Color> sideColors = [
    ClayColors.player1,
    ClayColors.player2,
    ClayColors.player4,
    ClayColors.player3,
  ];

  static Color colorOf(int playerIndex) =>
      sideColors[playerIndex % sideColors.length];

  static BarricadeSide sideOf(int playerIndex) =>
      playerSides[playerIndex % playerSides.length];

  final int index;
  final String name;
  final GridCoord position;
  final GridCoord startPosition;
  final int wallsRemaining;

  BarricadeSide get side => sideOf(index);
  Color get color => colorOf(index);

  BarricadePlayer copyWith({
    String? name,
    GridCoord? position,
    GridCoord? startPosition,
    int? wallsRemaining,
  }) {
    return BarricadePlayer(
      index: index,
      name: name ?? this.name,
      position: position ?? this.position,
      startPosition: startPosition ?? this.startPosition,
      wallsRemaining: wallsRemaining ?? this.wallsRemaining,
    );
  }
}

/// Hasil validasi pemasangan garis barikade (termasuk pengecekan BFS anti-kurung total).
@immutable
class WallValidationResult {
  const WallValidationResult({
    required this.isValid,
    this.errorMessage,
  });

  static const WallValidationResult valid = WallValidationResult(isValid: true);

  final bool isValid;
  final String? errorMessage;
}
