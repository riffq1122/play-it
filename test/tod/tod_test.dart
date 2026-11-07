import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
import 'package:play_it_app/core/strings/tod_strings.dart';
import 'package:play_it_app/features/tod/data/tod_bank_repository.dart';
import 'package:play_it_app/features/tod/models/tod_card.dart';
import 'package:play_it_app/features/tod/providers/tod_bank_controller.dart';
import 'package:play_it_app/features/tod/widgets/tod_flip_card.dart';

void main() {
  setUp(() {
    TodBankRepository.setMockInitialValues({});
  });

  group('TodBankController Unit Tests', () {
    test(
      'Validates empty/long/duplicate prompts, persists custom cards, and shuffles without repeat until deck exhausted',
      () async {
        final controller = TodBankController(random: Random(7));
        expect(controller.defaultPrompts.length, 30);

        expect(
          await controller.addPrompt(TodType.truth, '   '),
          equals(TodStrings.validationEmpty),
        );
        expect(
          await controller.addPrompt(TodType.dare, 'a' * 141),
          equals(TodStrings.validationTooLong),
        );

        expect(
          await controller.addPrompt(
            TodType.truth,
            'Pertanyaan kustom spesial?',
          ),
          isNull,
        );
        expect(controller.customPrompts.length, 1);

        // Case-insensitive duplicate rejected for same category
        expect(
          await controller.addPrompt(
            TodType.truth,
            '  pertanyaan   kustom SPESIAL? ',
          ),
          equals(TodStrings.validationDuplicate),
        );

        // Reload from mock storage preserves custom card
        final reloaded = TodBankController(random: Random(7));
        await reloaded.load();
        expect(reloaded.customPrompts.length, 1);
        expect(
          reloaded.customPrompts.first.text,
          'Pertanyaan kustom spesial?',
        );

        // Draw all 16 truth prompts without repeat
        final drawn = <TodPrompt>{};
        for (var i = 0; i < 16; i++) {
          drawn.add(reloaded.drawPrompt(TodType.truth));
        }
        expect(drawn.length, 16);

        // Delete custom card
        await reloaded.removeCustomPrompt(reloaded.customPrompts.first);
        expect(reloaded.customPrompts, isEmpty);
      },
    );
  });

  group('TodScreen & TodBankScreen Widget Tests', () {
    testWidgets(
      'Standalone /tod picks Blue (Truth) & Purple (Dare) cards, flips to front, and manages custom cards without overflow at 320dp 1.3x',
      (tester) async {
        tester.view.physicalSize = const Size(320 * 2, 900 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final todBank = TodBankController(random: Random(3));

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              textScaler: TextScaler.linear(1.3),
              size: Size(320, 900),
            ),
            child: PlayItApp(
              initialRoute: AppRoutes.tod,
              todBankController: todBank,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Pick Truth mode (blue)
        await tester.tap(
          find.bySemanticsLabel(TodStrings.pickTruthSemanticLabel),
        );
        await tester.pumpAndSettle();

        // Tap card to flip
        await tester.tap(find.byType(TodFlipCard));
        await tester.pumpAndSettle();

        expect(find.byType(TodCardFront), findsOneWidget);
        expect(find.text(TodStrings.truthLabel.toUpperCase()), findsOneWidget);
        expect(find.text(TodStrings.pickAgainButton), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Pilih kembali kartu -> back to Home -> pick Dare card (purple)
        await tester.tap(find.text(TodStrings.pickAgainButton));
        await tester.pumpAndSettle();

        await tester.tap(
          find.bySemanticsLabel(TodStrings.pickDareSemanticLabel),
        );
        await tester.pumpAndSettle();

        // Tap card to flip
        await tester.tap(find.byType(TodFlipCard));
        await tester.pumpAndSettle();

        expect(find.byType(TodCardFront), findsOneWidget);
        expect(find.text(TodStrings.dareLabel.toUpperCase()), findsOneWidget);

        // Navigate to ToD Bank via top-right button and add a custom Dare card
        await tester.tap(find.bySemanticsLabel(TodStrings.cardBankTooltip));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.enterText(
          find.byType(TextField),
          'Kartu uji coba baru',
        );
        await tester.ensureVisible(find.text(TodStrings.addCardButton));
        await tester.tap(find.text(TodStrings.addCardButton));
        await tester.pumpAndSettle();

        expect(find.text(TodStrings.cardAddedSuccess), findsOneWidget);
        expect(find.text('Kartu uji coba baru'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
