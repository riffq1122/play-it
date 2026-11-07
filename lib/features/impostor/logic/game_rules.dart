import 'dart:math';

import '../models/player.dart';
import '../models/role.dart';

abstract final class GameRules {
  /// Mengeliminasi satu pemain hidup berdasarkan [playerId].
  /// Melempar [ArgumentError] jika id tidak ditemukan atau pemain sudah mati.
  static List<Player> eliminate(List<Player> players, int playerId) {
    final index = players.indexWhere((p) => p.id == playerId);
    if (index == -1) {
      throw ArgumentError.value(
        playerId,
        'playerId',
        'Pemain dengan id $playerId tidak ditemukan.',
      );
    }

    final target = players[index];
    if (!target.isAlive) {
      throw StateError('Pemain ${target.name} sudah tereliminasi.');
    }

    final updated = List<Player>.of(players);
    updated[index] = target.copyWith(isAlive: false);
    return List.unmodifiable(updated);
  }

  /// Mengecek apakah sudah ada pemenang:
  /// - Jika semua Impostor sudah tereliminasi -> [Winner.civilian]
  /// - Jika pemain hidup tersisa <= 2 dan Impostor masih hidup -> [Winner.impostor]
  /// - Selain itu -> `null` (game berlanjut)
  static Winner? checkWinner(List<Player> players) {
    final alive = players.where((p) => p.isAlive).toList(growable: false);
    final impostorAlive = alive.any((p) => p.role == Role.impostor);

    if (!impostorAlive) {
      return Winner.civilian;
    }

    if (alive.length <= 2) {
      return Winner.impostor;
    }

    return null;
  }

  /// Mengembalikan daftar pemain yang kalah sesuai pemenang:
  /// - Jika [Winner.civilian] menang -> Impostor kalah.
  /// - Jika [Winner.impostor] menang -> seluruh Civilian (hidup maupun tereliminasi) kalah.
  static List<Player> losers(List<Player> players, Winner winner) {
    final losingRole =
        winner == Winner.civilian ? Role.impostor : Role.civilian;
    return List.unmodifiable(
      players.where((p) => p.role == losingRole),
    );
  }

  /// Mengacak urutan pemain secara penuh menggunakan algoritma Fisher-Yates shuffle.
  static List<Player> clueOrder(List<Player> alivePlayers, [Random? random]) {
    if (alivePlayers.isEmpty) return const [];
    final rng = random ?? Random();
    final shuffled = List<Player>.of(alivePlayers);
    for (var i = shuffled.length - 1; i > 0; i--) {
      final j = rng.nextInt(i + 1);
      final temp = shuffled[i];
      shuffled[i] = shuffled[j];
      shuffled[j] = temp;
    }
    return List.unmodifiable(shuffled);
  }

  /// Mengembalikan set index nama yang kembar (case-insensitive, trim).
  /// Field kosong dianggap menggunakan nama default `Player {i+1}`.
  static Set<int> duplicateNameIndexes(List<String> names) {
    final normalized = <String>[];
    for (var i = 0; i < names.length; i++) {
      final raw = names[i].trim();
      final effective = raw.isEmpty ? 'Player ${i + 1}' : raw;
      normalized.add(effective.toLowerCase().replaceAll(RegExp(r'\s+'), ' '));
    }

    final counts = <String, int>{};
    for (final name in normalized) {
      counts[name] = (counts[name] ?? 0) + 1;
    }

    final duplicates = <int>{};
    for (var i = 0; i < normalized.length; i++) {
      if ((counts[normalized[i]] ?? 0) > 1) {
        duplicates.add(i);
      }
    }
    return duplicates;
  }
}
