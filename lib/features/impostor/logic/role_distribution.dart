import 'package:flutter/foundation.dart';

import '../../../core/strings/impostor_strings.dart';

@immutable
class RoleCount {
  const RoleCount({
    required this.civilian,
    required this.impostor,
    required this.mrWhite,
  });

  final int civilian;
  final int impostor;
  final int mrWhite;

  int get total => civilian + impostor + mrWhite;

  RoleCount copyWith({
    int? civilian,
    int? impostor,
    int? mrWhite,
  }) {
    return RoleCount(
      civilian: civilian ?? this.civilian,
      impostor: impostor ?? this.impostor,
      mrWhite: mrWhite ?? this.mrWhite,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is RoleCount &&
        other.civilian == civilian &&
        other.impostor == impostor &&
        other.mrWhite == mrWhite;
  }

  @override
  int get hashCode => Object.hash(civilian, impostor, mrWhite);

  @override
  String toString() =>
      'RoleCount(civilian: $civilian, impostor: $impostor, mrWhite: $mrWhite)';
}

abstract final class RoleDistribution {
  static const int minPlayers = 3;
  static const int maxPlayers = 12;

  /// Menghitung komposisi peran otomatis berdasarkan jumlah pemain [n] (3..12).
  /// Rumus:
  /// - mrWhite = 1 (selalu)
  /// - impostor = 1 (3-4), 2 (5-7), 3 (8-10), 4 (11-12)
  /// - civilian = n - impostor - mrWhite
  static RoleCount auto(int n) {
    if (n < minPlayers || n > maxPlayers) {
      throw ArgumentError.value(
        n,
        'n',
        'Jumlah pemain harus antara $minPlayers dan $maxPlayers.',
      );
    }

    const mrWhite = 1;
    final int impostor;
    if (n <= 4) {
      impostor = 1;
    } else if (n <= 7) {
      impostor = 2;
    } else if (n <= 10) {
      impostor = 3;
    } else {
      impostor = 4;
    }

    final civilian = n - impostor - mrWhite;
    return RoleCount(
      civilian: civilian,
      impostor: impostor,
      mrWhite: mrWhite,
    );
  }

  /// Menghitung komposisi peran kustom: civilian = n - impostor - mrWhite.
  static RoleCount custom(int n, int impostor, int mrWhite) {
    if (n < minPlayers || n > maxPlayers) {
      throw ArgumentError.value(
        n,
        'n',
        'Jumlah pemain harus antara $minPlayers dan $maxPlayers.',
      );
    }

    final civilian = n - impostor - mrWhite;
    return RoleCount(
      civilian: civilian,
      impostor: impostor,
      mrWhite: mrWhite,
    );
  }

  /// Mengoreksi nilai [impostor] dan [mrWhite] saat jumlah pemain [n] berubah
  /// di mode Kustom bila hasilnya tidak valid (mis. Civilian < 1 atau Impostor > Civilian).
  /// Urutan koreksi: kurangi Mr. White dulu (min 0), lalu Impostor (tetap min 1).
  static ({RoleCount count, bool wasAdjusted}) adjustForPlayerCount(
    int n,
    int impostor,
    int mrWhite,
  ) {
    if (n < minPlayers || n > maxPlayers) {
      throw ArgumentError.value(
        n,
        'n',
        'Jumlah pemain harus antara $minPlayers dan $maxPlayers.',
      );
    }

    var adjImpostor = impostor < 1 ? 1 : impostor;
    var adjMrWhite = mrWhite < 0 ? 0 : mrWhite;

    bool isValidState(int imp, int mw) {
      final civ = n - imp - mw;
      return imp >= 1 && mw >= 0 && civ >= 1 && imp <= civ;
    }

    while (!isValidState(adjImpostor, adjMrWhite)) {
      if (adjMrWhite > 0) {
        adjMrWhite--;
      } else if (adjImpostor > 1) {
        adjImpostor--;
      } else {
        break;
      }
    }

    final adjustedCount = custom(n, adjImpostor, adjMrWhite);
    final wasAdjusted = adjImpostor != impostor || adjMrWhite != mrWhite;
    return (count: adjustedCount, wasAdjusted: wasAdjusted);
  }
}

abstract final class RoleValidator {
  /// Memvalidasi [counts] dan mengembalikan daftar alasan pelanggaran.
  /// Mengembalikan list kosong jika komposisi valid.
  static List<String> validate(RoleCount counts) {
    final reasons = <String>[];

    if (counts.impostor < 1) {
      reasons.add(ImpostorStrings.riskyImpostorLessThanOne(counts.impostor));
    }

    if (counts.mrWhite < 0) {
      reasons.add(ImpostorStrings.riskyMrWhiteNegative(counts.mrWhite));
    }

    if (counts.civilian < 1) {
      reasons.add(ImpostorStrings.riskyCivilianLessThanOne(counts.civilian));
    } else if (counts.impostor > counts.civilian) {
      reasons.add(
        ImpostorStrings.riskyImpostorExceedsCivilian(
          counts.impostor,
          counts.civilian,
        ),
      );
    }

    return List.unmodifiable(reasons);
  }

  static bool isValid(RoleCount counts) => validate(counts).isEmpty;
}

