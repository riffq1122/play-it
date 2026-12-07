import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
import 'package:play_it_app/core/strings/app_strings.dart';
import 'package:play_it_app/core/strings/impostor_strings.dart';
import 'package:play_it_app/core/strings/ludo_strings.dart';
import 'package:play_it_app/features/impostor/data/word_bank_repository.dart';
import 'package:play_it_app/features/ludo/models/ludo_models.dart';
import 'package:play_it_app/features/ludo/providers/ludo_controller.dart';
import 'package:play_it_app/features/ludo/screens/ludo_game_placeholder_screen.dart';
import 'package:play_it_app/features/ludo/screens/ludo_setup_screen.dart';
import 'package:play_it_app/features/ludo/widgets/ludo_guide_drawer.dart';
import 'package:play_it_app/features/ludo/widgets/ludo_player_name_field.dart';
import 'package:play_it_app/features/settings/data/settings_repository.dart';
import 'package:play_it_app/features/spin_wheel/data/spin_wheel_repository.dart';
import 'package:play_it_app/features/tod/data/tod_bank_repository.dart';
import 'package:play_it_app/widgets/clay/clay_switch.dart';

void main() {
  setUp(() {
    WordBankRepository.setMockInitialValues({});
    TodBankRepository.setMockInitialValues({});
    SpinWheelRepository.setMockInitialValues({});
    SettingsRepository.setMockInitialValues({});
  });

  tearDown(() {
    WordBankRepository.setMockInitialValues();
    TodBankRepository.setMockInitialValues();
    SpinWheelRepository.setMockInitialValues();
    SettingsRepository.setMockInitialValues();
  });

  group('LudoController Unit Tests', () {
    test('defaults to 2 players (Red & Yellow) and challenges OFF', () {
      final controller = LudoController();

      expect(controller.playerCount, 2);
      expect(controller.activePlayerNames, ['Player 1', 'Player 2']);
      expect(
        controller.activePlayerColors,
        [LudoPlayerColor.red, LudoPlayerColor.yellow],
      );
      expect(controller.challengesEnabled, isFalse);
      expect(controller.challengeType, LudoChallengeType.tod);
      expect(controller.canStartGame, isTrue);
    });

    test('updates player count within 2..4 and assigns clockwise Ludo colors', () {
      final controller = LudoController();

      controller.setPlayerCount(3);
      expect(controller.playerCount, 3);
      expect(controller.activePlayerColors, [
        LudoPlayerColor.red,
        LudoPlayerColor.green,
        LudoPlayerColor.yellow,
      ]);

      controller.setPlayerCount(4);
      expect(controller.playerCount, 4);
      expect(controller.activePlayerColors, [
        LudoPlayerColor.red,
        LudoPlayerColor.green,
        LudoPlayerColor.yellow,
        LudoPlayerColor.blue,
      ]);

      controller.setPlayerCount(1);
      expect(controller.playerCount, 4);
      controller.setPlayerCount(5);
      expect(controller.playerCount, 4);
    });

    test('detects case-insensitive duplicate player names and blocks start', () {
      final controller = LudoController();
      controller.setPlayerCount(3);
      controller.updatePlayerName(0, 'Budi');
      controller.updatePlayerName(1, ' budi ');

      expect(controller.duplicateNameIndexes, {0, 1});
      expect(controller.canStartGame, isFalse);

      controller.updatePlayerName(1, 'Sari');
      expect(controller.duplicateNameIndexes, isEmpty);
      expect(controller.canStartGame, isTrue);
    });

    test('builds accurate LudoGameConfig with challenge toggle and type', () {
      final controller = LudoController();
      controller.setPlayerCount(3);
      controller.updatePlayerName(0, 'Andi');
      controller.updatePlayerName(1, ''); // falls back to default Player 2
      controller.updatePlayerName(2, 'Citra');
      controller.setChallengesEnabled(true);
      controller.setChallengeType(LudoChallengeType.spinWheel);

      final config = controller.buildGameConfig();
      expect(config.playerCount, 3);
      expect(config.players.map((p) => p.name).toList(), [
        'Andi',
        'Player 2',
        'Citra',
      ]);
      expect(config.players.map((p) => p.color).toList(), [
        LudoPlayerColor.red,
        LudoPlayerColor.green,
        LudoPlayerColor.yellow,
      ]);
      expect(config.challengesEnabled, isTrue);
      expect(config.challengeType, LudoChallengeType.spinWheel);
    });
  });

  group('LudoSetupScreen Widget Tests', () {
    testWidgets(
      'selects 2/3/4 players, validates duplicate names, toggles challenge & selects Spin Wheel / ToD',
      (tester) async {
        final controller = LudoController();

        await tester.pumpWidget(
          PlayItApp(
            ludoController: controller,
            initialRoute: AppRoutes.ludo,
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(LudoSetupScreen), findsOneWidget);
        expect(find.byType(LudoPlayerNameField), findsNWidgets(2));
        expect(find.text(LudoStrings.colorRed), findsOneWidget);
        expect(find.text(LudoStrings.colorYellow), findsOneWidget);
        expect(find.text(AppStrings.spinWheel), findsNothing);
        expect(find.text(AppStrings.truthOrDare), findsNothing);

        // Switch to 4 players
        await tester.tap(find.text(LudoStrings.playerCountOption(4)));
        await tester.pumpAndSettle();
        expect(find.byType(LudoPlayerNameField), findsNWidgets(4));
        expect(find.text(LudoStrings.colorGreen), findsOneWidget);
        expect(find.text(LudoStrings.colorBlue), findsOneWidget);

        // Duplicate name shows warning and blocks starting
        await tester.enterText(find.byType(TextField).at(0), 'Raka');
        await tester.enterText(find.byType(TextField).at(1), 'raka');
        await tester.pumpAndSettle();
        expect(find.text(LudoStrings.duplicateNameError), findsNWidgets(2));

        // Resolve duplicate
        await tester.enterText(find.byType(TextField).at(1), 'Dina');
        await tester.pumpAndSettle();
        expect(find.text(LudoStrings.duplicateNameError), findsNothing);

        // Toggle challenges ON -> both Spin Wheel & Truth or Dare appear
        final challengeSwitch = find.byType(ClaySwitch);
        await tester.ensureVisible(challengeSwitch);
        await tester.tap(challengeSwitch);
        await tester.pumpAndSettle();

        expect(controller.challengesEnabled, isTrue);
        expect(find.text(AppStrings.spinWheel), findsOneWidget);
        expect(find.text(AppStrings.truthOrDare), findsOneWidget);

        // Select Spin Wheel
        await tester.ensureVisible(find.text(AppStrings.spinWheel));
        await tester.tap(find.text(AppStrings.spinWheel));
        await tester.pumpAndSettle();
        expect(controller.challengeType, LudoChallengeType.spinWheel);

        // Tap Start Game -> opens preview screen with configured values
        final startButton = find.text(LudoStrings.startGame);
        await tester.ensureVisible(startButton);
        await tester.tap(startButton);
        await tester.pumpAndSettle();

        expect(find.byType(LudoGamePlaceholderScreen), findsOneWidget);
        expect(find.text('Raka'), findsOneWidget);
        expect(find.text('Dina'), findsOneWidget);
        expect(
          find.text('${LudoStrings.challengeOnPrefix}: ${AppStrings.spinWheel}'),
          findsOneWidget,
        );

        // Back to setup and turn challenges OFF
        final backBtn = find.text(LudoStrings.backToSetupButton);
        await tester.ensureVisible(backBtn);
        await tester.tap(backBtn);
        await tester.pumpAndSettle();

        expect(find.byType(LudoSetupScreen), findsOneWidget);
        await tester.ensureVisible(find.byType(ClaySwitch));
        await tester.tap(find.byType(ClaySwitch));
        await tester.pumpAndSettle();

        expect(controller.challengesEnabled, isFalse);
        expect(find.text(AppStrings.spinWheel), findsNothing);
      },
    );

    testWidgets('opens LudoGuideDrawer and switches between Cara Main and Aturan', (
      tester,
    ) async {
      await tester.pumpWidget(
        const PlayItApp(initialRoute: AppRoutes.ludo),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.bySemanticsLabel(ImpostorStrings.gameMenuTooltip),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LudoGuideDrawer), findsOneWidget);
      expect(find.text(LudoStrings.howToPlaySectionTitle), findsOneWidget);

      await tester.tap(find.text(ImpostorStrings.rulesTab));
      await tester.pumpAndSettle();

      expect(find.text(LudoStrings.rulesSectionTitle), findsOneWidget);
    });

    testWidgets('renders without overflow across compact and wide screens', (
      tester,
    ) async {
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      const matrix = <({double width, double height, double textScale})>[
        (width: 320, height: 568, textScale: 1.2),
        (width: 360, height: 640, textScale: 1.0),
        (width: 412, height: 915, textScale: 1.2),
      ];

      for (final entry in matrix) {
        tester.view.physicalSize = Size(entry.width * 2, entry.height * 2);
        tester.view.devicePixelRatio = 2.0;
        tester.platformDispatcher.textScaleFactorTestValue = entry.textScale;

        final controller = LudoController()
          ..setPlayerCount(4)
          ..setChallengesEnabled(true);

        await tester.pumpWidget(
          PlayItApp(
            key: ValueKey('${entry.width}x${entry.height}@${entry.textScale}'),
            ludoController: controller,
            initialRoute: AppRoutes.ludo,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason:
              'LudoSetupScreen overflow at ${entry.width}x${entry.height} (${entry.textScale}x)',
        );
      }
    });
  });
}
