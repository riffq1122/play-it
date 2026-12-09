import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/features/impostor/logic/game_rules.dart';
import 'package:play_it_app/features/impostor/models/player.dart';
import 'package:play_it_app/features/impostor/models/role.dart';

List<Player> buildPlayers() {
  return [
    const Player(id: 0, name: 'C1', role: Role.civilian, word: 'Kopi'),
    const Player(id: 1, name: 'C2', role: Role.civilian, word: 'Kopi'),
    const Player(id: 2, name: 'I1', role: Role.impostor, word: 'Teh'),
    const Player(id: 3, name: 'MW', role: Role.mrWhite, word: null),
  ];
}

void main() {
  group('GameRules Tests', () {
    test('eliminate marks only the targeted alive player as not alive', () {
      const initial = [
        Player(id: 0, name: 'A', role: Role.civilian, word: 'Kopi'),
        Player(id: 1, name: 'B', role: Role.impostor, word: 'Teh'),
        Player(id: 2, name: 'C', role: Role.civilian, word: 'Kopi'),
        Player(id: 3, name: 'D', role: Role.mrWhite, word: null),
      ];
      final after = GameRules.eliminate(initial, 2);

      expect(after[0].isAlive, isTrue);
      expect(after[1].isAlive, isTrue);
      expect(after[2].isAlive, isFalse);
      expect(after[3].isAlive, isTrue);
    });

    test('eliminate throws on invalid id or already eliminated player', () {
      const initial = [
        Player(id: 0, name: 'A', role: Role.civilian, word: 'Kopi'),
        Player(id: 1, name: 'B', role: Role.impostor, word: 'Teh'),
        Player(id: 2, name: 'C', role: Role.civilian, word: 'Kopi'),
      ];
      expect(() => GameRules.eliminate(initial, 99), throwsArgumentError);

      final afterFirst = GameRules.eliminate(initial, 0);
      expect(() => GameRules.eliminate(afterFirst, 0), throwsStateError);
    });

    test('Win condition (Mr. White = 0, 1 Impostor): Civilian wins when Impostor eliminated; Impostor wins when Impostor >= Civilian', () {
      const players = [
        Player(id: 0, name: 'C1', role: Role.civilian, word: 'Kopi'),
        Player(id: 1, name: 'C2', role: Role.civilian, word: 'Kopi'),
        Player(id: 2, name: 'C3', role: Role.civilian, word: 'Kopi'),
        Player(id: 3, name: 'I1', role: Role.impostor, word: 'Teh'),
      ];

      // Eliminate Impostor -> Civilian wins immediately
      final afterImpElim = GameRules.eliminate(players, 3);
      expect(GameRules.checkWinner(afterImpElim), equals(Winner.civilian));

      // Eliminate C1 -> 2 Civilians vs 1 Impostor -> game continues
      final afterC1 = GameRules.eliminate(players, 0);
      expect(GameRules.checkWinner(afterC1), isNull);

      // Eliminate C2 -> 1 Civilian vs 1 Impostor -> Impostor wins!
      final afterC2 = GameRules.eliminate(afterC1, 1);
      expect(GameRules.checkWinner(afterC2), equals(Winner.impostor));
    });

    test('Win condition (Multi-Impostor): Impostor wins as soon as alive Impostor >= alive Civilian (Mr. White not counted as Civilian)', () {
      const players = [
        Player(id: 0, name: 'C1', role: Role.civilian, word: 'Kopi'),
        Player(id: 1, name: 'C2', role: Role.civilian, word: 'Kopi'),
        Player(id: 2, name: 'C3', role: Role.civilian, word: 'Kopi'),
        Player(id: 3, name: 'I1', role: Role.impostor, word: 'Teh'),
        Player(id: 4, name: 'I2', role: Role.impostor, word: 'Teh'),
        Player(id: 5, name: 'MW', role: Role.mrWhite, word: null),
      ];

      // Eliminate C1 -> 2 Civilians, 2 Impostors, 1 Mr. White alive.
      // Because Impostor alive (2) >= Civilian alive (2), Impostor wins!
      final afterC1 = GameRules.eliminate(players, 0);
      expect(GameRules.checkWinner(afterC1), equals(Winner.impostor));
    });

    test('Win condition (with Mr. White): Civilian only wins after BOTH all Impostors and all Mr. Whites are eliminated', () {
      const players = [
        Player(id: 0, name: 'C1', role: Role.civilian, word: 'Kopi'),
        Player(id: 1, name: 'C2', role: Role.civilian, word: 'Kopi'),
        Player(id: 2, name: 'C3', role: Role.civilian, word: 'Kopi'),
        Player(id: 3, name: 'I1', role: Role.impostor, word: 'Teh'),
        Player(id: 4, name: 'MW', role: Role.mrWhite, word: null),
      ];

      // Eliminate I1 -> 3 Civilians & 1 Mr. White left -> Game continues!
      final afterI1 = GameRules.eliminate(players, 3);
      expect(GameRules.checkWinner(afterI1), isNull);

      // Eliminate MW and MW guesses wrong -> Civilian wins!
      final afterMW = GameRules.eliminate(afterI1, 4);
      expect(
        GameRules.checkWinner(afterMW, mrWhiteGuessedCorrectly: false),
        equals(Winner.civilian),
      );
    });

    test('Win condition (Mr. White): Mr. White wins by guessing Civilian word or surviving to final 2 without Impostors', () {
      const players = [
        Player(id: 0, name: 'C1', role: Role.civilian, word: 'Kopi'),
        Player(id: 1, name: 'C2', role: Role.civilian, word: 'Kopi'),
        Player(id: 2, name: 'I1', role: Role.impostor, word: 'Teh'),
        Player(id: 3, name: 'MW', role: Role.mrWhite, word: null),
      ];

      // Case A: Mr. White eliminated and guesses Civilian word correctly
      final afterMWElim = GameRules.eliminate(players, 3);
      expect(GameRules.checkMrWhiteGuess('  kopi ', 'Kopi'), isTrue);
      expect(GameRules.checkMrWhiteGuess('Teh', 'Kopi'), isFalse);
      expect(
        GameRules.checkWinner(afterMWElim, mrWhiteGuessedCorrectly: true),
        equals(Winner.mrWhite),
      );

      // Case B: Impostor eliminated first, then C1 eliminated -> 2 players left (C2 and MW) -> Mr. White wins!
      final afterI1 = GameRules.eliminate(players, 2);
      expect(GameRules.checkWinner(afterI1), isNull); // 3 alive (C1, C2, MW)
      final afterC1 = GameRules.eliminate(afterI1, 0); // 2 alive (C2, MW)
      expect(GameRules.checkWinner(afterC1), equals(Winner.mrWhite));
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
      const players = [
        Player(id: 0, name: 'A', role: Role.civilian, word: 'Kopi'),
        Player(id: 1, name: 'B', role: Role.impostor, word: 'Teh'),
        Player(id: 2, name: 'C', role: Role.civilian, word: 'Kopi'),
        Player(id: 3, name: 'D', role: Role.mrWhite, word: null),
      ];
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
