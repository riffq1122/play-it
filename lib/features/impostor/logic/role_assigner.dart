import 'dart:math';

import '../models/player.dart';
import '../models/role.dart';
import '../models/word_pair.dart';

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

class RoleAssigner {
  RoleAssigner([Random? random]) : _random = random ?? Random();

  final Random _random;

  static const int minPlayers = 3;
  static const int maxPlayers = 12;

  List<Role> rolesFor(int playerCount) {
    if (playerCount < minPlayers || playerCount > maxPlayers) {
      throw ArgumentError.value(
        playerCount,
        'playerCount',
        'Jumlah pemain harus antara $minPlayers dan $maxPlayers.',
      );
    }

    final roles = <Role>[
      Role.impostor,
      for (var i = 1; i < playerCount; i++) Role.civilian,
    ];
    roles.shuffle(_random);
    return roles;
  }

  RoleAssignmentResult assign(List<String> names, WordPair pair) {
    if (names.length < minPlayers || names.length > maxPlayers) {
      throw ArgumentError.value(
        names.length,
        'names',
        'Jumlah pemain harus antara $minPlayers dan $maxPlayers.',
      );
    }

    final roles = rolesFor(names.length);
    final swapWords = _random.nextBool();
    final civilianWord = swapWords ? pair.second : pair.first;
    final impostorWord = swapWords ? pair.first : pair.second;

    final players = <Player>[];
    for (var i = 0; i < names.length; i++) {
      final role = roles[i];
      final trimmedName = names[i].trim();
      final effectiveName =
          trimmedName.isEmpty ? 'Player ${i + 1}' : trimmedName;

      players.add(
        Player(
          id: i,
          name: effectiveName,
          role: role,
          word: role == Role.impostor ? impostorWord : civilianWord,
        ),
      );
    }

    return RoleAssignmentResult(
      players: List.unmodifiable(players),
      civilianWord: civilianWord,
      impostorWord: impostorWord,
    );
  }
}
