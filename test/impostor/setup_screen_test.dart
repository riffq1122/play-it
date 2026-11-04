import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
import 'package:play_it_app/core/strings/app_strings.dart';
import 'package:play_it_app/core/strings/impostor_strings.dart';
import 'package:play_it_app/features/impostor/data/word_bank_repository.dart';
import 'package:play_it_app/features/impostor/providers/impostor_game_controller.dart';
import 'package:play_it_app/features/impostor/providers/word_bank_controller.dart';

void main() {
  setUp(() {
    WordBankRepository.setMockInitialValues({});
  });

  group('ImpostorSetupScreen Widget & Accessibility Tests', () {
    testWidgets(
      'Stepper adjusts player count 3..12, duplicate names show error, and switch toggles challenge options',
      (tester) async {
        final gameController = ImpostorGameController();
        final wordBank = WordBankController();

        await tester.pumpWidget(
          PlayItApp(
            initialRoute: AppRoutes.impostor,
            gameController: gameController,
            wordBankController: wordBank,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('4'), findsOneWidget);

        // Decrease to 3 players
        await tester.tap(
          find.bySemanticsLabel(ImpostorStrings.decreasePlayerSemanticLabel),
        );
        await tester.pumpAndSettle();
        expect(find.text('3'), findsOneWidget);
        expect(
          find.text(ImpostorStrings.roleCompositionInfo(3)),
          findsOneWidget,
        );

        // Enter duplicate name in first field -> match 'Player 2'
        await tester.enterText(find.byType(TextField).first, 'Player 2');
        await tester.pumpAndSettle();

        expect(find.text(ImpostorStrings.duplicateNameError), findsWidgets);
        expect(gameController.canStartGame, isFalse);

        // Fix duplicate name
        await tester.enterText(find.byType(TextField).first, 'Andi');
        await tester.pumpAndSettle();
        expect(find.text(ImpostorStrings.duplicateNameError), findsNothing);
        expect(gameController.canStartGame, isTrue);

        // Enable challenge switch
        await tester.tap(find.byType(Switch));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.spinWheel), findsOneWidget);
        expect(find.text(AppStrings.truthOrDare), findsOneWidget);
      },
    );

    testWidgets(
      'Renders without overflow at 320dp width with 1.3x font scale and meets tap target guidelines',
      (tester) async {
        tester.view.physicalSize = const Size(320 * 2, 900 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final handle = tester.ensureSemantics();

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              textScaler: TextScaler.linear(1.3),
              size: Size(320, 900),
            ),
            child: const PlayItApp(initialRoute: AppRoutes.impostor),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        handle.dispose();
      },
    );
  });
}
