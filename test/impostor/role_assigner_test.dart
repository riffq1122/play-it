import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/features/impostor/logic/role_assigner.dart';
import 'package:play_it_app/features/impostor/models/role.dart';
import 'package:play_it_app/features/impostor/models/word_pair.dart';

void main() {
  group('RoleAssigner Tests', () {
    const samplePair = WordPair(first: 'Kopi', second: 'Teh');

    test('Assigns exactly 1 Impostor and N-1 Civilians for 3 to 12 players', () {
      final assigner = RoleAssigner(Random(42));

      for (var count = 3; count <= 12; count++) {
        final names = List.generate(count, (i) => 'Player ${i + 1}');
        final result = assigner.assign(names, samplePair);

        expect(result.players.length, count);
        final impostors =
            result.players.where((p) => p.role == Role.impostor).toList();
        final civilians =
            result.players.where((p) => p.role == Role.civilian).toList();

        expect(impostors.length, 1);
        expect(civilians.length, count - 1);
      }
    });

    test('Civilians share civilianWord and Impostor receives impostorWord', () {
      final assigner = RoleAssigner(Random(7));
      final names = ['Andi', 'Budi', 'Citra', 'Dewi', 'Eka'];
      final result = assigner.assign(names, samplePair);

      expect(result.civilianWord, isNot(equals(result.impostorWord)));
      expect(
        {result.civilianWord, result.impostorWord},
        equals({'Kopi', 'Teh'}),
      );

      for (final player in result.players) {
        if (player.role == Role.impostor) {
          expect(player.word, equals(result.impostorWord));
        } else {
          expect(player.word, equals(result.civilianWord));
        }
        expect(player.isAlive, isTrue);
      }
    });

    test('Both sides of WordPair can be selected as civilianWord', () {
      final chosenCivilianWords = <String>{};
      final names = ['A', 'B', 'C'];

      for (var seed = 0; seed < 25; seed++) {
        final assigner = RoleAssigner(Random(seed));
        final result = assigner.assign(names, samplePair);
        chosenCivilianWords.add(result.civilianWord);
      }

      expect(chosenCivilianWords, containsAll(['Kopi', 'Teh']));
    });

    test('Throws ArgumentError when player count is < 3 or > 12', () {
      final assigner = RoleAssigner(Random(1));

      expect(
        () => assigner.assign(['P1', 'P2'], samplePair),
        throwsArgumentError,
      );
      expect(
        () => assigner.assign(
          List.generate(13, (i) => 'P$i'),
          samplePair,
        ),
        throwsArgumentError,
      );
    });
  });
}

