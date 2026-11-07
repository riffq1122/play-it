import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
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

    test('WordBankMode controls randomPair source and prevents customOnly/mixed when customPairs is empty', () async {
      final controller = WordBankController();
      await controller.load();

      // Default mode is defaultOnly
      expect(controller.mode, WordBankMode.defaultOnly);

      // Attempt to set customOnly or mixed while customPairs is empty -> stays defaultOnly
      controller.setMode(WordBankMode.customOnly);
      expect(controller.mode, WordBankMode.defaultOnly);
      controller.setMode(WordBankMode.mixed);
      expect(controller.mode, WordBankMode.defaultOnly);

      // Add custom pair -> now customOnly and mixed are allowed
      await controller.addPair('Jeruk', 'Lemon');
      controller.setMode(WordBankMode.customOnly);
      expect(controller.mode, WordBankMode.customOnly);
      expect(
        controller.randomPair(),
        equals(const WordPair(first: 'Jeruk', second: 'Lemon', isCustom: true)),
      );

      controller.setMode(WordBankMode.defaultOnly);
      expect(controller.randomPair().isCustom, isFalse);

      // Removing the last custom pair resets mode to defaultOnly
      controller.setMode(WordBankMode.customOnly);
      await controller.removeCustomPair(controller.customPairs.first);
      expect(controller.mode, WordBankMode.defaultOnly);
    });

    testWidgets('Delete button shows confirmation dialog before deleting', (tester) async {
      final wordBank = WordBankController();
      await wordBank.load();
      await wordBank.addPair('Jeruk', 'Lemon');

      await tester.pumpWidget(
        PlayItApp(
          initialRoute: AppRoutes.wordBank,
          wordBankController: wordBank,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Jeruk'), findsOneWidget);
      expect(find.text('Lemon'), findsOneWidget);

      // Tap delete button -> opens confirmation dialog
      final deleteBtn = find.bySemanticsLabel(
        ImpostorStrings.deletePairSemanticLabel('Jeruk', 'Lemon'),
      );
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();

      expect(find.text(ImpostorStrings.deleteWordConfirmMessage), findsOneWidget);
      expect(find.text(ImpostorStrings.cancel), findsOneWidget);
      expect(find.text(ImpostorStrings.deleteWordButton), findsOneWidget);

      // Tap "Batal" -> closes dialog without deleting
      await tester.tap(find.text(ImpostorStrings.cancel));
      await tester.pumpAndSettle();

      expect(find.text(ImpostorStrings.deleteWordConfirmMessage), findsNothing);
      expect(wordBank.customPairs.length, 1);
      expect(find.text('Jeruk'), findsOneWidget);

      // Tap delete button again -> tap "Hapus" -> deletes and closes dialog
      await tester.tap(deleteBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.text(ImpostorStrings.deleteWordButton));
      await tester.pumpAndSettle();

      expect(find.text(ImpostorStrings.deleteWordConfirmMessage), findsNothing);
      expect(wordBank.customPairs, isEmpty);
      expect(find.text('Jeruk'), findsNothing);
    });
  });
}
