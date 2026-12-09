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

  /// Mengecek apakah tebakan kata Civilian oleh Mr. White benar
  /// (case-insensitive, mengabaikan spasi di awal/akhir/ganda).
  static bool checkMrWhiteGuess(String guess, String civilianWord) {
    String normalize(String s) =>
        s.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final normalizedGuess = normalize(guess);
    if (normalizedGuess.isEmpty) return false;
    return normalizedGuess == normalize(civilianWord);
  }

  /// Mengecek apakah sudah ada pemenang (dicek setiap selesai eliminasi):
  /// - Mr. White menang jika:
  ///   1) Menebak kata Civilian dengan benar saat tereliminasi ([mrWhiteGuessedCorrectly] == true).
  ///   2) Tidak ada Impostor hidup, Mr. White masih hidup, dan tersisa <= 2 pemain hidup.
  /// - Civilian menang jika:
  ///   Semua Impostor dan semua Mr. White tereliminasi (dan tebakan Mr. White salah).
  /// - Impostor menang jika:
  ///   Impostor hidup >= Civilian hidup (Mr. White tidak dihitung sebagai Civilian).
  /// - Selain itu -> `null` (game lanjut).
  static Winner? checkWinner(
    List<Player> players, {
    bool mrWhiteGuessedCorrectly = false,
  }) {
    if (mrWhiteGuessedCorrectly) {
      return Winner.mrWhite;
    }

    final alive = players.where((p) => p.isAlive).toList(growable: false);
    final aliveCivilians =
        alive.where((p) => p.role == Role.civilian).length;
    final aliveImpostors =
        alive.where((p) => p.role == Role.impostor).length;
    final aliveMrWhites =
        alive.where((p) => p.role == Role.mrWhite).length;

    if (aliveImpostors == 0 && aliveMrWhites == 0) {
      return Winner.civilian;
    }

    if (aliveImpostors == 0 && aliveMrWhites > 0 && alive.length <= 2) {
      return Winner.mrWhite;
    }

    if (aliveImpostors > 0 && aliveImpostors >= aliveCivilians) {
      return Winner.impostor;
    }

    return null;
  }

  /// Mengembalikan daftar pemain yang kalah sesuai pemenang:
  /// - Jika [Winner.civilian] menang -> Impostor dan Mr. White kalah.
  /// - Jika [Winner.impostor] menang -> Civilian dan Mr. White kalah.
  /// - Jika [Winner.mrWhite] menang -> Civilian dan Impostor kalah.
  static List<Player> losers(List<Player> players, Winner winner) {
    return List.unmodifiable(
      players.where((p) {
        switch (winner) {
          case Winner.civilian:
            return p.role != Role.civilian;
          case Winner.impostor:
            return p.role != Role.impostor;
          case Winner.mrWhite:
            return p.role != Role.mrWhite;
        }
      }),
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
