import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
import 'package:play_it_app/core/strings/app_locale.dart';
import 'package:play_it_app/core/strings/impostor_strings.dart';
import 'package:play_it_app/features/impostor/data/default_word_pairs.dart';
import 'package:play_it_app/features/impostor/data/word_bank_repository.dart';
import 'package:play_it_app/features/impostor/models/word_pair.dart';
import 'package:play_it_app/features/impostor/providers/word_bank_controller.dart';

void main() {
  group('WordBankController Tests', () {
    setUp(() {
      AppLocale.setSystemLocaleOverrideForTest(() => const Locale('id', 'ID'));
      AppLocale.syncWithSystemLocale();
      WordBankRepository.setMockInitialValues({});
    });

    tearDown(() {
      AppLocale.setSystemLocaleOverrideForTest(null);
    });

    test('Starts with default pairs and supports both regular add and transient overwrite', () async {
      final controller = WordBankController();
      await controller.load();

      expect(controller.defaultPairs.length, defaultWordPairs.length);
      expect(controller.customPairs, isEmpty);
      expect(controller.totalCount, defaultWordPairs.length);

      final err = await controller.addPair('Jeruk', 'Lemon');
      expect(err, isNull);
      expect(controller.customPairs.length, 1);
      expect(controller.totalCount, defaultWordPairs.length + 1);

      // Regular add appends to customPairs
      final err2 = await controller.addPair('Mangga', 'Pepaya');
      expect(err2, isNull);
      expect(controller.customPairs.length, 2);

      // Transient overwrite replaces with a single custom pair and switches to customOnly
      final err3 = await controller.addPair('Durian', 'Nangka', overwrite: true);
      expect(err3, isNull);
      expect(controller.customPairs.length, 1);
      expect(
        controller.customPairs.first,
        equals(const WordPair(first: 'Durian', second: 'Nangka', isCustom: true)),
      );
      expect(controller.mode, WordBankMode.customOnly);

      // Clear custom word resets to empty and defaultOnly mode
      await controller.clearCustomWord();
      expect(controller.customPairs, isEmpty);
      expect(controller.mode, WordBankMode.defaultOnly);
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

    test('WordBankMode controls randomPair source between defaultOnly and customOnly', () async {
      final controller = WordBankController();
      await controller.load();

      // Default mode is defaultOnly
      expect(controller.mode, WordBankMode.defaultOnly);

      // Add transient custom pair -> switches to customOnly and returns the single custom pair
      await controller.addPair('Jeruk', 'Lemon', overwrite: true);
      expect(controller.mode, WordBankMode.customOnly);
      expect(
        controller.randomPair(),
        equals(const WordPair(first: 'Jeruk', second: 'Lemon', isCustom: true)),
      );

      controller.setMode(WordBankMode.defaultOnly);
      expect(controller.randomPair().isCustom, isFalse);

      // Clearing the custom pair resets mode to defaultOnly
      controller.setMode(WordBankMode.customOnly);
      await controller.clearCustomWord();
      expect(controller.mode, WordBankMode.defaultOnly);
    });

    testWidgets('Submitting a custom pair in WordBankScreen saves it and auto-pops back to setup', (tester) async {
      final wordBank = WordBankController();
      await wordBank.load();

      await tester.pumpWidget(
        PlayItApp(
          initialRoute: AppRoutes.impostor,
          wordBankController: wordBank,
        ),
      );
      await tester.pumpAndSettle();

      // Tap "Tambahan" in setup screen -> sets mode to customOnly & navigates to WordBankScreen
      await tester.ensureVisible(find.text(ImpostorStrings.wordSourceCustom));
      await tester.tap(find.text(ImpostorStrings.wordSourceCustom));
      await tester.pumpAndSettle();

      expect(wordBank.mode, WordBankMode.customOnly);
      expect(find.text(ImpostorStrings.addWordPairHeader), findsOneWidget);
      expect(find.text(ImpostorStrings.customWordsHeader), findsNothing);

      // Enter custom pair and submit -> auto-pops back to setup screen
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Jeruk');
      await tester.enterText(fields.at(1), 'Lemon');
      await tester.tap(find.text(ImpostorStrings.addWordPairButton));
      await tester.pumpAndSettle();

      expect(wordBank.customPairs.length, 1);
      expect(find.text(ImpostorStrings.startGame), findsOneWidget);
    });
  });
}
