import 'package:flutter/material.dart';

import '../../../core/strings/app_strings.dart';
import '../../../core/strings/ludo_strings.dart';
import '../../../theme/clay_colors.dart';

/// Warna resmi keempat markas papan Ludo searah jarum jam:
/// Kiri-Atas (Merah), Kanan-Atas (Hijau), Kanan-Bawah (Kuning), Kiri-Bawah (Biru).
enum LudoPlayerColor {
  red,
  green,
  yellow,
  blue;

  Color get color {
    switch (this) {
      case LudoPlayerColor.red:
        return ClayColors.red;
      case LudoPlayerColor.green:
        return ClayColors.green;
      case LudoPlayerColor.yellow:
        return ClayColors.primary;
      case LudoPlayerColor.blue:
        return ClayColors.sky;
    }
  }

  Color get softColor {
    switch (this) {
      case LudoPlayerColor.red:
        return ClayColors.coralLight;
      case LudoPlayerColor.green:
        return ClayColors.mintLight;
      case LudoPlayerColor.yellow:
        return ClayColors.violetLight;
      case LudoPlayerColor.blue:
        return ClayColors.skyLight;
    }
  }

  String get label {
    switch (this) {
      case LudoPlayerColor.red:
        return LudoStrings.colorRed;
      case LudoPlayerColor.green:
        return LudoStrings.colorGreen;
      case LudoPlayerColor.yellow:
        return LudoStrings.colorYellow;
      case LudoPlayerColor.blue:
        return LudoStrings.colorBlue;
    }
  }

  /// Susunan warna berdasarkan jumlah pemain agar mode 2 pemain duduk berseberangan diagonal.
  static List<LudoPlayerColor> forPlayerCount(int count) {
    switch (count) {
      case 2:
        return const [LudoPlayerColor.red, LudoPlayerColor.yellow];
      case 3:
        return const [
          LudoPlayerColor.red,
          LudoPlayerColor.green,
          LudoPlayerColor.yellow,
        ];
      case 4:
      default:
        return const [
          LudoPlayerColor.red,
          LudoPlayerColor.green,
          LudoPlayerColor.yellow,
          LudoPlayerColor.blue,
        ];
    }
  }
}

/// Jenis tantangan hukuman yang dapat dipilih di akhir permainan Ludo.
enum LudoChallengeType {
  spinWheel,
  tod;

  String get label {
    switch (this) {
      case LudoChallengeType.spinWheel:
        return AppStrings.spinWheel;
      case LudoChallengeType.tod:
        return AppStrings.truthOrDare;
    }
  }
}

/// Data konfigurasi satu pemain hasil halaman setup Ludo.
@immutable
class LudoPlayerConfig {
  const LudoPlayerConfig({
    required this.index,
    required this.name,
    required this.color,
  });

  final int index;
  final String name;
  final LudoPlayerColor color;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LudoPlayerConfig &&
          index == other.index &&
          name == other.name &&
          color == other.color;

  @override
  int get hashCode => Object.hash(index, name, color);
}

/// Snapshot konfigurasi permainan Ludo yang diserahkan dari Setup ke layar gameplay.
@immutable
class LudoGameConfig {
  const LudoGameConfig({
    required this.players,
    required this.challengesEnabled,
    required this.challengeType,
  });

  final List<LudoPlayerConfig> players;
  final bool challengesEnabled;
  final LudoChallengeType challengeType;

  int get playerCount => players.length;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LudoGameConfig &&
          challengesEnabled == other.challengesEnabled &&
          challengeType == other.challengeType &&
          _listEquals(players, other.players);

  @override
  int get hashCode => Object.hash(
    challengesEnabled,
    challengeType,
    Object.hashAll(players),
  );

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
