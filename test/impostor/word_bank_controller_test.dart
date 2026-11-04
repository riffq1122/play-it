import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/core/strings/impostor_strings.dart';
import 'package:play_it_app/features/impostor/data/word_bank_repository.dart';
import 'package:play_it_app/features/impostor/models/word_pair.dart';
import 'package:play_it_app/features/impostor/providers/word_bank_controller.dart';

void main() {
  group('WordBankController Tests', () {
    setUp(() {
      WordBankRepository.setMockInitialValues({});
    });

    test('Starts with 30 default pairs and adds/persists custom pairs', () async {
      final controller = WordBankController();
      await controller.load();

      expect(controller.defaultPairs.length, 30);
      expect(controller.customPairs, isEmpty);
      expect(controller.totalCount, 30);

      final err = await controller.addPair('Jeruk', 'Lemon');
      expect(err, isNull);
      expect(controller.customPairs.length, 1);
      expect(controller.totalCount, 31);

      // Verify persistence in a new controller instance
      final reloaded = WordBankController();
      await reloaded.load();
      expect(reloaded.customPairs.length, 1);
      expect(
        reloaded.customPairs.first,
        equals(const WordPair(first: 'Jeruk', second: 'Lemon', isCustom: true)),
      );

      // Remove custom pair
      await reloaded.removeCustomPair(reloaded.customPairs.first);
      expect(reloaded.customPairs, isEmpty);
    });

    test('Validates empty, identical, and duplicate word pairs', () async {
      final controller = WordBankController();
      await controller.load();

      expect(
        await controller.addPair('', 'Teh'),
        equals(ImpostorStrings.wordValidationEmpty),
      );
      expect(
        await controller.addPair('Susu', 'susu'),
        equals(ImpostorStrings.wordValidationSame),
      );
      // Duplicate against default Kopi-Teh (even in reversed order)
      expect(
        await controller.addPair('teh', 'KOPI'),
        equals(ImpostorStrings.wordValidationDuplicate),
      );
    });
  });
}
