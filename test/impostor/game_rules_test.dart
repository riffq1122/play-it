import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/features/impostor/logic/game_rules.dart';
import 'package:play_it_app/features/impostor/models/player.dart';
import 'package:play_it_app/features/impostor/models/role.dart';

void main() {
  group('GameRules Tests', () {
    List<Player> buildPlayers() => const [
      Player(id: 0, name: 'A', role: Role.civilian, word: 'Kopi'),
      Player(id: 1, name: 'B', role: Role.impostor, word: 'Teh'),
      Player(id: 2, name: 'C', role: Role.civilian, word: 'Kopi'),
      Player(id: 3, name: 'D', role: Role.civilian, word: 'Kopi'),
    ];

    test('eliminate marks only the targeted alive player as not alive', () {
      final initial = buildPlayers();
      final after = GameRules.eliminate(initial, 2);

      expect(after[0].isAlive, isTrue);
      expect(after[1].isAlive, isTrue);
      expect(after[2].isAlive, isFalse);
      expect(after[3].isAlive, isTrue);
    });

    test('eliminate throws on invalid id or already eliminated player', () {
      final initial = buildPlayers();
      expect(() => GameRules.eliminate(initial, 99), throwsArgumentError);

      final afterFirst = GameRules.eliminate(initial, 0);
      expect(() => GameRules.eliminate(afterFirst, 0), throwsStateError);
    });

    test('Civilian wins immediately when Impostor is eliminated', () {
      final initial = buildPlayers();
      final after = GameRules.eliminate(initial, 1); // Impostor eliminated

      expect(GameRules.checkWinner(after), equals(Winner.civilian));

      final losers = GameRules.losers(after, Winner.civilian);
      expect(losers.length, 1);
      expect(losers.first.role, equals(Role.impostor));
      expect(losers.first.name, equals('B'));
    });

    test('Game continues when a Civilian is eliminated and > 2 alive remain', () {
      final initial = buildPlayers();
      final afterOne = GameRules.eliminate(initial, 0); // 3 alive left

      expect(GameRules.checkWinner(afterOne), isNull);
    });

    test('Impostor wins when 2 players remain alive and Impostor is alive', () {
      final initial = buildPlayers();
      final afterOne = GameRules.eliminate(initial, 0); // 3 alive
      final afterTwo = GameRules.eliminate(afterOne, 2); // 2 alive (B & D)

      expect(GameRules.checkWinner(afterTwo), equals(Winner.impostor));

      // All civilians (both alive and eliminated) get the challenge
      final losers = GameRules.losers(afterTwo, Winner.impostor);
      expect(losers.map((p) => p.name).toList(), equals(['A', 'C', 'D']));
      expect(losers.every((p) => p.role == Role.civilian), isTrue);
    });

    test('3-player edge case: first elimination always decides winner', () {
      const threePlayers = [
        Player(id: 0, name: 'P1', role: Role.impostor, word: 'Teh'),
        Player(id: 1, name: 'P2', role: Role.civilian, word: 'Kopi'),
        Player(id: 2, name: 'P3', role: Role.civilian, word: 'Kopi'),
      ];

      // Case A: Civilian eliminated -> 2 left -> Impostor wins
      final civOut = GameRules.eliminate(threePlayers, 1);
      expect(GameRules.checkWinner(civOut), equals(Winner.impostor));

      // Case B: Impostor eliminated -> Civilian wins
      final impOut = GameRules.eliminate(threePlayers, 0);
      expect(GameRules.checkWinner(impOut), equals(Winner.civilian));
    });

    test('duplicateNameIndexes detects case-insensitive duplicates', () {
      final dupes = GameRules.duplicateNameIndexes([
        'Budi',
        '  budi  ',
        'Andi',
      ]);
      expect(dupes, equals({0, 1}));

      final noDupes = GameRules.duplicateNameIndexes([
        'Player 1',
        'Player 2',
        'Player 3',
      ]);
      expect(noDupes, isEmpty);
    });

    test('clueOrder shuffles players randomly using Fisher-Yates', () {
      final players = buildPlayers();
      final orderings = <String>{};

      for (var seed = 0; seed < 20; seed++) {
        final order = GameRules.clueOrder(players, Random(seed));
        expect(order.length, equals(players.length));
        orderings.add(order.map((p) => p.name).join('-'));
      }

      // Fisher-Yates over 4 players produces more than 4 cyclic rotations
      expect(orderings.length, greaterThan(4));
    });
  });
}

