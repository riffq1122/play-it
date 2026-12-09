import 'dart:math';

import '../models/player.dart';
import '../models/role.dart';
import '../models/word_pair.dart';
import 'role_distribution.dart';

export 'role_distribution.dart';

class RoleAssignmentResult {
  const RoleAssignmentResult({
    required this.players,
    required this.civilianWord,
    required this.impostorWord,
  });

  final List<Player> players;
  final String civilianWord;
  final String impostorWord;
}

/// Fungsi murni untuk membagikan peran dan kata rahasia secara acak sesuai [counts].
/// - Civilian: menerima kata Civilian
/// - Impostor: menerima kata Impostor (mirip tapi berbeda)
/// - Mr. White: word = null
/// Peran diacak (shuffle) sehingga tidak bergantung pada urutan input nama.
RoleAssignmentResult assignRoles(
  List<String> names,
  RoleCount counts,
  WordPair pair, {
  Random? random,
}) {
  if (names.length < RoleDistribution.minPlayers ||
      names.length > RoleDistribution.maxPlayers) {
    throw ArgumentError.value(
      names.length,
      'names',
      'Jumlah pemain harus antara ${RoleDistribution.minPlayers} dan ${RoleDistribution.maxPlayers}.',
    );
  }

  if (counts.total != names.length) {
    throw ArgumentError(
      'Total RoleCount (${counts.total}) harus sama dengan jumlah pemain (${names.length}).',
    );
  }

  if (counts.civilian < 0 || counts.impostor < 0 || counts.mrWhite < 0) {
    throw ArgumentError('Jumlah tiap peran tidak boleh negatif.');
  }

  final rng = random ?? Random();

  final roles = <Role>[
    for (var i = 0; i < counts.civilian; i++) Role.civilian,
    for (var i = 0; i < counts.impostor; i++) Role.impostor,
    for (var i = 0; i < counts.mrWhite; i++) Role.mrWhite,
  ];
  roles.shuffle(rng);

  final swapWords = rng.nextBool();
  final civilianWord = swapWords ? pair.second : pair.first;
  final impostorWord = swapWords ? pair.first : pair.second;

  final players = <Player>[];
  for (var i = 0; i < names.length; i++) {
    final role = roles[i];
    final trimmedName = names[i].trim();
    final effectiveName =
        trimmedName.isEmpty ? 'Player ${i + 1}' : trimmedName;

    final String? word;
    switch (role) {
      case Role.civilian:
        word = civilianWord;
        break;
      case Role.impostor:
        word = impostorWord;
        break;
      case Role.mrWhite:
        word = null;
        break;
    }

    players.add(
      Player(
        id: i,
        name: effectiveName,
        role: role,
        word: word,
      ),
    );
  }

  return RoleAssignmentResult(
    players: List.unmodifiable(players),
    civilianWord: civilianWord,
    impostorWord: impostorWord,
  );
}

class RoleAssigner {
  RoleAssigner([Random? random]) : _random = random ?? Random();

  final Random _random;

  static const int minPlayers = RoleDistribution.minPlayers;
  static const int maxPlayers = RoleDistribution.maxPlayers;

  List<Role> rolesFor(int playerCount, {RoleCount? counts}) {
    if (playerCount < minPlayers || playerCount > maxPlayers) {
      throw ArgumentError.value(
        playerCount,
        'playerCount',
        'Jumlah pemain harus antara $minPlayers dan $maxPlayers.',
      );
    }

    final effectiveCounts = counts ?? RoleDistribution.auto(playerCount);
    final roles = <Role>[
      for (var i = 0; i < effectiveCounts.civilian; i++) Role.civilian,
      for (var i = 0; i < effectiveCounts.impostor; i++) Role.impostor,
      for (var i = 0; i < effectiveCounts.mrWhite; i++) Role.mrWhite,
    ];
    roles.shuffle(_random);
    return roles;
  }

  RoleAssignmentResult assign(
    List<String> names,
    WordPair pair, {
    RoleCount? counts,
  }) {
    if (names.length < minPlayers || names.length > maxPlayers) {
      throw ArgumentError.value(
        names.length,
        'names',
        'Jumlah pemain harus antara $minPlayers dan $maxPlayers.',
      );
    }

    final effectiveCounts = counts ?? RoleDistribution.auto(names.length);
    return assignRoles(
      names,
      effectiveCounts,
      pair,
      random: _random,
    );
  }
}
