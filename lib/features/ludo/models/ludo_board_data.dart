import 'ludo_models.dart';

/// Arah panah penanda pada petak start masing-masing warna.
enum LudoArrowDirection {
  up,
  right,
  down,
  left,
}

/// Data murni geometri & koordinat papan Ludo 15x15 (terpisah dari komponen UI).
///
/// Tata letak warna searah jarum jam mengikuti gambar referensi:
/// - **Biru**: kiri-atas (`rows 0..5, cols 0..5`)
/// - **Merah**: kanan-atas (`rows 0..5, cols 9..14`)
/// - **Hijau**: kanan-bawah (`rows 9..14, cols 9..14`)
/// - **Kuning**: kiri-bawah (`rows 9..14, cols 0..5`)
///
/// Offset logika tetap tidak berubah: Merah `0`, Hijau `13`, Kuning `26`, Biru `39`.
abstract final class LudoBoardData {
  static const int gridSize = 15;
  static const int yardSpan = 6;

  /// Koordinat sudut kiri-atas `(row, col)` untuk masing-masing kandang (yard 6x6).
  static const Map<LudoColor, (int, int)> yardOrigins = {
    LudoColor.blue: (0, 0),
    LudoColor.red: (0, 9),
    LudoColor.green: (9, 9),
    LudoColor.yellow: (9, 0),
  };

  /// Koordinat 52 petak jalur bersama (`abs 0..51`) bergerak searah jarum jam.
  static const List<(int, int)> sharedTrackCoordinates = [
    // Lengan atas kanan, bergerak turun (abs 0..4) — Start Merah di abs 0
    (1, 8), // 0: Start Merah (panah bawah)
    (2, 8), // 1
    (3, 8), // 2
    (4, 8), // 3
    (5, 8), // 4
    // Lengan kanan atas, bergerak ke kanan (abs 5..10)
    (6, 9), // 5
    (6, 10), // 6
    (6, 11), // 7
    (6, 12), // 8: Petak Aman Bintang
    (6, 13), // 9
    (6, 14), // 10
    // Ujung kanan tengah & sudut kanan bawah (abs 11..12)
    (7, 14), // 11: Pintu masuk lajur akhir Hijau
    (8, 14), // 12
    // Lengan kanan bawah, bergerak ke kiri (abs 13..17) — Start Hijau di abs 13
    (8, 13), // 13: Start Hijau (panah kiri)
    (8, 12), // 14
    (8, 11), // 15
    (8, 10), // 16
    (8, 9), // 17
    // Lengan bawah kanan, bergerak turun (abs 18..23)
    (9, 8), // 18
    (10, 8), // 19
    (11, 8), // 20
    (12, 8), // 21: Petak Aman Bintang
    (13, 8), // 22
    (14, 8), // 23
    // Ujung bawah tengah & sudut kiri bawah (abs 24..25)
    (14, 7), // 24: Pintu masuk lajur akhir Kuning
    (14, 6), // 25
    // Lengan bawah kiri, bergerak naik (abs 26..30) — Start Kuning di abs 26
    (13, 6), // 26: Start Kuning (panah atas)
    (12, 6), // 27
    (11, 6), // 28
    (10, 6), // 29
    (9, 6), // 30
    // Lengan kiri bawah, bergerak ke kiri (abs 31..36)
    (8, 5), // 31
    (8, 4), // 32
    (8, 3), // 33
    (8, 2), // 34: Petak Aman Bintang
    (8, 1), // 35
    (8, 0), // 36
    // Ujung kiri tengah & sudut kiri atas (abs 37..38)
    (7, 0), // 37: Pintu masuk lajur akhir Biru
    (6, 0), // 38
    // Lengan kiri atas, bergerak ke kanan (abs 39..43) — Start Biru di abs 39
    (6, 1), // 39: Start Biru (panah kanan)
    (6, 2), // 40
    (6, 3), // 41
    (6, 4), // 42
    (6, 5), // 43
    // Lengan atas kiri, bergerak naik (abs 44..49)
    (5, 6), // 44
    (4, 6), // 45
    (3, 6), // 46
    (2, 6), // 47: Petak Aman Bintang
    (1, 6), // 48
    (0, 6), // 49
    // Ujung atas tengah & sudut kanan atas (abs 50..51)
    (0, 7), // 50: Pintu masuk lajur akhir Merah
    (0, 8), // 51
  ];

  /// 4 petak aman bertanda bintang (di luar 4 petak start).
  static const Set<int> starSafeSquares = {8, 21, 34, 47};

  /// Pemetaan petak start absolut ke warna pemiliknya.
  static const Map<int, LudoColor> startSquareOwners = {
    0: LudoColor.red,
    13: LudoColor.green,
    26: LudoColor.yellow,
    39: LudoColor.blue,
  };

  /// Arah panah pada masing-masing petak start absolut.
  static const Map<int, LudoArrowDirection> startSquareArrows = {
    0: LudoArrowDirection.down,
    13: LudoArrowDirection.left,
    26: LudoArrowDirection.up,
    39: LudoArrowDirection.right,
  };

  /// Koordinat 5 petak lajur akhir (`relative position 52..56`) menuju pusat papan.
  static const Map<LudoColor, List<(int, int)>> homeColumns = {
    LudoColor.red: [
      (1, 7),
      (2, 7),
      (3, 7),
      (4, 7),
      (5, 7),
    ],
    LudoColor.green: [
      (7, 13),
      (7, 12),
      (7, 11),
      (7, 10),
      (7, 9),
    ],
    LudoColor.yellow: [
      (13, 7),
      (12, 7),
      (11, 7),
      (10, 7),
      (9, 7),
    ],
    LudoColor.blue: [
      (7, 1),
      (7, 2),
      (7, 3),
      (7, 4),
      (7, 5),
    ],
  };

  /// Titik pusat `(row, col)` di dalam masing-masing segitiga finish tengah (`position 57`).
  static const Map<LudoColor, (double, double)> finishTriangleCenters = {
    LudoColor.red: (6.55, 7.5), // Segitiga atas
    LudoColor.green: (7.5, 8.45), // Segitiga kanan
    LudoColor.yellow: (8.45, 7.5), // Segitiga bawah
    LudoColor.blue: (7.5, 6.55), // Segitiga kiri
  };

  /// Mengembalikan 4 titik pusat slot bidak `(row, col)` membentuk formasi
  /// belah ketupat di tengah 4 segitiga motif jam pasir kandang.
  static List<(double, double)> yardSlotCenters(LudoColor color) {
    final (baseRow, baseCol) = yardOrigins[color]!;
    return [
      (baseRow + 1.55, baseCol + 3.0), // Segitiga atas
      (baseRow + 3.0, baseCol + 4.45), // Segitiga kanan
      (baseRow + 4.45, baseCol + 3.0), // Segitiga bawah
      (baseRow + 3.0, baseCol + 1.55), // Segitiga kiri
    ];
  }

  /// Menghitung titik pusat `(row, col)` dalam skala `0..15` untuk menggambar bidak.
  static (double, double) tokenBoardPosition(LudoToken token) {
    if (token.isInYard) {
      final slots = yardSlotCenters(token.color);
      return slots[(token.index - 1) % slots.length];
    }

    if (token.isOnTrack) {
      final abs = token.absolutePosition!;
      final (r, c) = sharedTrackCoordinates[abs];
      return (r + 0.5, c + 0.5);
    }

    if (token.isInHomeColumn) {
      final stepIndex = token.position - 52; // 0..4
      final (r, c) = homeColumns[token.color]![stepIndex];
      return (r + 0.5, c + 0.5);
    }

    return finishTriangleCenters[token.color]!;
  }
}
