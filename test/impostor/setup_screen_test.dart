 import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
import 'package:play_it_app/core/strings/app_strings.dart';
import 'package:play_it_app/core/strings/impostor_strings.dart';
import 'package:play_it_app/features/impostor/data/word_bank_repository.dart';
import 'package:play_it_app/features/impostor/providers/impostor_game_controller.dart';
import 'package:play_it_app/features/impostor/providers/word_bank_controller.dart';
import 'package:play_it_app/features/impostor/widgets/challenge_selector.dart';
import 'package:play_it_app/widgets/clay/clay_switch.dart';

void main() {
  setUp(() {
    WordBankRepository.setMockInitialValues({});
  });

  group('ImpostorSetupScreen Widget & Accessibility Tests', () {
    testWidgets(
      'Stepper adjusts player count 3..12, shows 3-player warning, toggles Custom mode & blocks risky composition with dialog, and toggles challenge placeholder cards',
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

        // Default opens at 3 players with 1 Civilian, 1 Impostor, 1 Mr. White and 3-player warning
        expect(gameController.playerCount, 3);
        expect(find.text('3'), findsOneWidget);
        expect(find.byType(TextField), findsNWidgets(3));
        expect(
          find.text(
            ImpostorStrings.roleCompositionSummary(
              total: 3,
              civilian: 1,
              impostor: 1,
              mrWhite: 1,
            ),
          ),
          findsOneWidget,
        );
        expect(find.text(ImpostorStrings.threePlayersWarning), findsOneWidget);

        // Decrease button is disabled at 3 players (minimum)
        await tester.tap(
          find.bySemanticsLabel(ImpostorStrings.decreasePlayerSemanticLabel),
        );
        await tester.pumpAndSettle();
        expect(gameController.playerCount, 3);

        // Increase to 4 players -> 2 Civilian, 1 Impostor, 1 Mr. White and hides 3-player warning
        await tester.tap(
          find.bySemanticsLabel(ImpostorStrings.increasePlayerSemanticLabel),
        );
        await tester.pumpAndSettle();
        expect(find.text('4'), findsOneWidget);
        expect(find.byType(TextField), findsNWidgets(4));
        expect(
          find.text(
            ImpostorStrings.roleCompositionSummary(
              total: 4,
              civilian: 2,
              impostor: 1,
              mrWhite: 1,
            ),
          ),
          findsOneWidget,
        );
        expect(find.text(ImpostorStrings.threePlayersWarning), findsNothing);

        // Switch to Custom mode
        await tester.tap(find.text(ImpostorStrings.modeCustom));
        await tester.pumpAndSettle();

        // Increase Impostor from 1 to 2 (with 4 players & 1 Mr. White -> 1 Civilian, 2 Impostor -> Risky!)
        await tester.tap(
          find.bySemanticsLabel(ImpostorStrings.increaseImpostorSemanticLabel),
        );
        await tester.pumpAndSettle();
        expect(gameController.isCompositionRisky, isTrue);

        // Tap "Mulai Game" -> Risky composition dialog appears with "Ubah" button
        await tester.ensureVisible(find.text(ImpostorStrings.startGame));
        await tester.tap(find.text(ImpostorStrings.startGame));
        await tester.pumpAndSettle();

        expect(
          find.text(ImpostorStrings.riskyCompositionDialogTitle),
          findsOneWidget,
        );
        expect(
          find.text(ImpostorStrings.changeCompositionButton),
          findsOneWidget,
        );

        // Dismiss dialog via "Ubah"
        await tester.tap(find.text(ImpostorStrings.changeCompositionButton));
        await tester.pumpAndSettle();

        // Switch back to Auto mode
        await tester.ensureVisible(find.text(ImpostorStrings.modeAuto));
        await tester.tap(find.text(ImpostorStrings.modeAuto));
        await tester.pumpAndSettle();
        expect(gameController.isCompositionRisky, isFalse);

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

        // Enable challenge switch (ClaySwitch)
        expect(gameController.challengesEnabled, isFalse);
        await tester.ensureVisible(find.byType(ClaySwitch));
        await tester.tap(find.byType(ClaySwitch));
        await tester.pumpAndSettle();

        expect(gameController.challengesEnabled, isTrue);
        expect(gameController.challengeType, ChallengeType.tod);
        expect(find.text(AppStrings.spinWheel), findsOneWidget);
        expect(find.text(AppStrings.truthOrDare), findsOneWidget);
        expect(find.text(AppStrings.comingSoon), findsNothing);
        expect(find.byIcon(Icons.check_rounded), findsOneWidget);

        // Select Spin Wheel challenge type
        await tester.ensureVisible(find.text(AppStrings.spinWheel));
        await tester.tap(find.text(AppStrings.spinWheel));
        await tester.pumpAndSettle();
        expect(gameController.challengeType, ChallengeType.spinWheel);
        expect(find.byIcon(Icons.check_rounded), findsOneWidget);

        // Open sidebar guide drawer via menu button
        await tester.ensureVisible(
          find.bySemanticsLabel(ImpostorStrings.gameMenuTooltip),
        );
        await tester.tap(
          find.bySemanticsLabel(ImpostorStrings.gameMenuTooltip),
        );
        await tester.pumpAndSettle();

        expect(find.text(ImpostorStrings.guideHeaderTitle), findsOneWidget);
        expect(find.text(ImpostorStrings.howToPlayTab), findsOneWidget);
        expect(find.text(ImpostorStrings.rulesTab), findsOneWidget);

        // Default tab is "Cara Main": verify all 6 steps are displayed
        for (final step in ImpostorStrings.howToPlaySteps) {
          expect(find.text(step), findsOneWidget);
        }

        // Switch to "Aturan" tab: verify all 6 rules are displayed
        await tester.tap(find.text(ImpostorStrings.rulesTab));
        await tester.pumpAndSettle();

        for (final rule in ImpostorStrings.ruleItems) {
          expect(find.text(rule), findsOneWidget);
        }

        // Close sidebar guide drawer
        await tester.tap(
          find.bySemanticsLabel(ImpostorStrings.closeGuideTooltip),
        );
        await tester.pumpAndSettle();
        expect(find.text(ImpostorStrings.guideHeaderTitle), findsNothing);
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
