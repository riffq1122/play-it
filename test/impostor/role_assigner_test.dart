import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/core/strings/app_locale.dart';
import 'package:play_it_app/features/impostor/logic/role_assigner.dart';
import 'package:play_it_app/features/impostor/models/role.dart';
import 'package:play_it_app/features/impostor/models/word_pair.dart';

void main() {
  setUp(() {
    AppLocale.setSystemLocaleOverrideForTest(() => const Locale('id', 'ID'));
    AppLocale.syncWithSystemLocale();
  });

  tearDown(() {
    AppLocale.setSystemLocaleOverrideForTest(null);
  });

  const samplePair = WordPair(first: 'Kopi', second: 'Teh');

  group('RoleDistribution.auto Tests', () {
    test('Calculates exact automatic composition for n = 3..12', () {
      const expectedTable = <int, (int civilian, int impostor, int mrWhite)>{
        3: (1, 1, 1),
        4: (2, 1, 1),
        5: (3, 1, 1),
        6: (4, 1, 1),
        7: (4, 2, 1),
        8: (5, 2, 1),
        9: (6, 2, 1),
        10: (6, 3, 1),
        11: (7, 3, 1),
        12: (8, 3, 1),
      };

      for (var n = 3; n <= 12; n++) {
        final count = RoleDistribution.auto(n);
        final expected = expectedTable[n]!;

        expect(count.total, equals(n), reason: 'total for n=$n');
        expect(count.civilian, equals(expected.$1), reason: 'civilian for n=$n');
        expect(count.impostor, equals(expected.$2), reason: 'impostor for n=$n');
        expect(count.mrWhite, equals(expected.$3), reason: 'mrWhite for n=$n');
        expect(RoleValidator.isValid(count), isTrue);
      }
    });

    test('Rejects n < 3 and n > 12 with ArgumentError', () {
      expect(() => RoleDistribution.auto(0), throwsArgumentError);
      expect(() => RoleDistribution.auto(2), throwsArgumentError);
      expect(() => RoleDistribution.auto(13), throwsArgumentError);
      expect(() => RoleDistribution.auto(20), throwsArgumentError);
    });
  });

  group('RoleDistribution.custom & RoleValidator Tests', () {
    test('Calculates civilian as remaining players (total - impostor - mrWhite)', () {
      final count = RoleDistribution.custom(8, 3, 1);
      expect(count.total, 8);
      expect(count.civilian, 4);
      expect(count.impostor, 3);
      expect(count.mrWhite, 1);
      expect(RoleValidator.validate(count), isEmpty);
    });

    test('Rejects Impostor = 0', () {
      final count = RoleDistribution.custom(5, 0, 1);
      final reasons = RoleValidator.validate(count);
      expect(reasons, isNotEmpty);
      expect(RoleValidator.isValid(count), isFalse);
    });

    test('Accepts Mr. White = 0 when composition is valid', () {
      final count = RoleDistribution.custom(5, 2, 0);
      expect(count.civilian, 3);
      expect(RoleValidator.validate(count), isEmpty);
      expect(RoleValidator.isValid(count), isTrue);
    });

    test('Rejects Civilian < 1', () {
      final zeroCiv = RoleDistribution.custom(4, 3, 1);
      expect(zeroCiv.civilian, 0);
      expect(RoleValidator.isValid(zeroCiv), isFalse);
      expect(RoleValidator.validate(zeroCiv), isNotEmpty);

      final negativeCiv = RoleDistribution.custom(3, 3, 1);
      expect(negativeCiv.civilian, -1);
      expect(RoleValidator.isValid(negativeCiv), isFalse);
    });

    test('Rejects Impostor > Civilian', () {
      final risky = RoleDistribution.custom(8, 4, 1); // 3 Civilian, 4 Impostor, 1 Mr. White
      expect(risky.civilian, 3);
      expect(RoleValidator.isValid(risky), isFalse);
      final reasons = RoleValidator.validate(risky);
      expect(reasons, isNotEmpty);
      expect(reasons.first, contains('Jumlah Impostor (4) melebihi Civilian (3)'));
    });

    test('Accepts Impostor == Civilian (consistent with Auto mode)', () {
      final equal3 = RoleDistribution.custom(3, 1, 1); // 1 Civ, 1 Imp, 1 MW
      expect(equal3.civilian, 1);
      expect(RoleValidator.isValid(equal3), isTrue);

      final equal5 = RoleDistribution.custom(5, 2, 1); // 2 Civ, 2 Imp, 1 MW
      expect(equal5.civilian, 2);
      expect(RoleValidator.isValid(equal5), isTrue);
    });

    test('Auto-correction when player count changes produces valid composition (reduces Mr. White first, then Impostor)', () {
      // Case 1: 8 players (4 Civ, 3 Imp, 1 MW) reduced to 6 players
      // Reducing Mr. White (1 -> 0) gives 3 Civ, 3 Imp, 0 MW -> valid!
      final res1 = RoleDistribution.adjustForPlayerCount(6, 3, 1);
      expect(res1.wasAdjusted, isTrue);
      expect(res1.count.mrWhite, 0);
      expect(res1.count.impostor, 3);
      expect(res1.count.civilian, 3);
      expect(RoleValidator.isValid(res1.count), isTrue);

      // Case 2: 11 players (6 Civ, 4 Imp, 1 MW) reduced to 3 players
      // Reduces Mr. White (1 -> 0), then Impostor (4 -> 1) -> 2 Civ, 1 Imp, 0 MW
      final res2 = RoleDistribution.adjustForPlayerCount(3, 4, 1);
      expect(res2.wasAdjusted, isTrue);
      expect(res2.count.mrWhite, 0);
      expect(res2.count.impostor, 1);
      expect(res2.count.civilian, 2);
      expect(RoleValidator.isValid(res2.count), isTrue);
    });
  });

  group('assignRoles Tests', () {
    test('Assigns exact role counts, Mr. White has null word, and Civilian/Impostor get distinct words', () {
      final names = List.generate(8, (i) => 'Player ${i + 1}');
      final counts = RoleDistribution.auto(8); // 5 Civ, 2 Imp, 1 MW
      final result = assignRoles(names, counts, samplePair, random: Random(42));

      expect(result.players.length, 8);
      final civilians =
          result.players.where((p) => p.role == Role.civilian).toList();
      final impostors =
          result.players.where((p) => p.role == Role.impostor).toList();
      final mrWhites =
          result.players.where((p) => p.role == Role.mrWhite).toList();

      expect(civilians.length, 5);
      expect(impostors.length, 2);
      expect(mrWhites.length, 1);

      expect(result.civilianWord, isNot(equals(result.impostorWord)));
      expect(
        {result.civilianWord, result.impostorWord},
        equals({'Kopi', 'Teh'}),
      );

      for (final p in civilians) {
        expect(p.word, equals(result.civilianWord));
      }
      for (final p in impostors) {
        expect(p.word, equals(result.impostorWord));
      }
      for (final p in mrWhites) {
        expect(p.word, isNull);
      }
    });

    test('Shuffles roles randomly across repeated calls (does not depend on name input order)', () {
      final names = ['Andi', 'Budi', 'Citra', 'Dewi', 'Eka', 'Fajar'];
      final counts = RoleDistribution.auto(6); // 4 Civ, 1 Imp, 1 MW
      final patterns = <String>{};

      for (var seed = 0; seed < 20; seed++) {
        final res = assignRoles(names, counts, samplePair, random: Random(seed));
        final pattern = res.players.map((p) => p.role.name).join('-');
        patterns.add(pattern);
      }

      expect(patterns.length, greaterThan(5));
    });

    test('Throws ArgumentError when player count is < 3 or > 12', () {
      expect(
        () => assignRoles(
          ['P1', 'P2'],
          const RoleCount(civilian: 1, impostor: 1, mrWhite: 0),
          samplePair,
        ),
        throwsArgumentError,
      );
      expect(
        () => assignRoles(
          List.generate(13, (i) => 'P$i'),
          const RoleCount(civilian: 8, impostor: 4, mrWhite: 1),
          samplePair,
        ),
        throwsArgumentError,
      );
    });
  });
}
