import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
import 'package:play_it_app/core/strings/app_strings.dart';
import 'package:play_it_app/core/strings/hand_slap_strings.dart';
import 'package:play_it_app/core/strings/impostor_strings.dart';
import 'package:play_it_app/core/strings/ludo_strings.dart';
import 'package:play_it_app/core/strings/spin_wheel_strings.dart';
import 'package:play_it_app/core/strings/tod_strings.dart';
import 'package:play_it_app/features/barricade/models/barricade_models.dart';
import 'package:play_it_app/features/barricade/providers/barricade_controller.dart';
import 'package:play_it_app/features/barricade/screens/barricade_screen.dart';
import 'package:play_it_app/features/barricade/widgets/barricade_punishment.dart'
    as barricade_punishment;
import 'package:play_it_app/features/hand_slap/hand_slap_punishment.dart'
    as hand_slap_punishment;
import 'package:play_it_app/features/impostor/data/word_bank_repository.dart';
import 'package:play_it_app/features/impostor/models/role.dart';
import 'package:play_it_app/features/impostor/models/word_pair.dart';
import 'package:play_it_app/features/impostor/providers/impostor_game_controller.dart';
import 'package:play_it_app/features/impostor/widgets/challenge_selector.dart';
import 'package:play_it_app/features/ludo/logic/ludo_logic.dart';
import 'package:play_it_app/features/ludo/models/ludo_models.dart';
import 'package:play_it_app/features/ludo/providers/ludo_controller.dart';
import 'package:play_it_app/features/settings/data/settings_repository.dart';
import 'package:play_it_app/features/settings/providers/settings_controller.dart';
import 'package:play_it_app/features/spin_wheel/data/spin_wheel_repository.dart';
import 'package:play_it_app/features/spin_wheel/providers/spin_wheel_controller.dart';
import 'package:play_it_app/features/spin_wheel/screens/spin_wheel_punishment_screen.dart';
import 'package:play_it_app/theme/app_theme.dart';
import 'package:play_it_app/widgets/clay/clay_switch.dart';
import 'package:provider/provider.dart';

void main() {
  setUp(() {
    SpinWheelRepository.setMockInitialValues({});
    SettingsRepository.setMockInitialValues({});
    WordBankRepository.setMockInitialValues({});
  });

  tearDown(() {
    SpinWheelRepository.setMockInitialValues();
    SettingsRepository.setMockInitialValues();
    WordBankRepository.setMockInitialValues();
  });

  group('SpinWheelPunishmentScreen & 4-Game Integration Tests', () {
    testWidgets(
      'SpinWheelPunishmentScreen completes multi-player turns and pops true',
      (tester) async {
        final spinController = SpinWheelController(random: Random(7));
        bool? poppedResult;

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<SpinWheelController>.value(
                value: spinController,
              ),
              ChangeNotifierProvider<SettingsController>(
                create: (_) => SettingsController(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: MediaQuery(
                data: const MediaQueryData(disableAnimations: true),
                child: Builder(
                  builder: (context) => Scaffold(
                    body: Center(
                      child: ElevatedButton(
                        onPressed: () async {
                          poppedResult = await Navigator.of(context).push<bool>(
                            MaterialPageRoute<bool>(
                              builder: (_) => SpinWheelPunishmentScreen(
                                loserNames: const ['Andi', 'Budi'],
                                subtitle: SpinWheelStrings.punishmentSubtitle,
                              ),
                            ),
                          );
                        },
                        child: const Text('Buka'),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Buka'));
        await tester.pumpAndSettle();

        // Giliran Pemain 1: Andi (1/2)
        expect(find.text(ImpostorStrings.turnOf('Andi')), findsOneWidget);
        expect(
          find.text(ImpostorStrings.challengeTurnProgress(1, 2)),
          findsOneWidget,
        );

        await tester.tap(find.text(SpinWheelStrings.spinButtonLabel));
        await tester.pumpAndSettle();

        // Dialog hasil muncul dengan badge nama pemain & tombol Pemain Berikutnya
        expect(find.text(SpinWheelStrings.resultDialogTitle), findsOneWidget);
        expect(find.text('Andi'), findsOneWidget);
        expect(find.text(TodStrings.nextLoserButton), findsOneWidget);

        await tester.tap(find.text(TodStrings.nextLoserButton));
        await tester.pumpAndSettle();

        // Giliran Pemain 2: Budi (2/2)
        expect(find.text(ImpostorStrings.turnOf('Budi')), findsOneWidget);
        expect(
          find.text(ImpostorStrings.challengeTurnProgress(2, 2)),
          findsOneWidget,
        );

        await tester.tap(find.text(SpinWheelStrings.spinButtonLabel));
        await tester.pumpAndSettle();

        expect(find.text('Budi'), findsOneWidget);
        expect(find.text(TodStrings.finishChallengesButton), findsOneWidget);

        await tester.tap(find.text(TodStrings.finishChallengesButton));
        await tester.pumpAndSettle();

        expect(poppedResult, isTrue);
      },
    );

    testWidgets(
      'SpinWheelPunishmentScreen renders cleanly without overflow at 320dp and 1.3x text scale',
      (tester) async {
        tester.view.physicalSize = const Size(320 * 2, 900 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        final spinController = SpinWheelController(random: Random(1));

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<SpinWheelController>.value(
                value: spinController,
              ),
              ChangeNotifierProvider<SettingsController>(
                create: (_) => SettingsController(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: MediaQuery(
                data: const MediaQueryData(
                  textScaler: TextScaler.linear(1.3),
                  size: Size(320, 900),
                ),
                child: SpinWheelPunishmentScreen(
                  loserNames: const ['Pemain 1', 'Pemain 2'],
                  subtitle: SpinWheelStrings.handSlapPunishmentSubtitle,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'ChallengeSelector enables Spin Wheel selection in Hand Slap, Barricade, and Ludo setup screens',
      (tester) async {
        // 1. Hand Slap setup screen
        await tester.pumpWidget(
          const PlayItApp(initialRoute: AppRoutes.handslap),
        );
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.comingSoon), findsNothing);
        await tester.ensureVisible(find.byType(ClaySwitch));
        await tester.tap(find.byType(ClaySwitch));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.spinWheel), findsOneWidget);
        expect(find.text(AppStrings.comingSoon), findsNothing);
        await tester.ensureVisible(find.text(AppStrings.spinWheel));
        await tester.tap(find.text(AppStrings.spinWheel));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.check_rounded), findsOneWidget);

        // 2. Barricade setup screen
        final barricadeController = BarricadeController();
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<SpinWheelController>(
                create: (_) => SpinWheelController(),
              ),
              ChangeNotifierProvider<SettingsController>(
                create: (_) => SettingsController(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: BarricadeScreen(controller: barricadeController),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.byType(ClaySwitch));
        await tester.tap(find.byType(ClaySwitch));
        await tester.pumpAndSettle();

        expect(
          barricadeController.punishmentType,
          BarricadePunishmentType.tod,
        );
        await tester.ensureVisible(find.text(AppStrings.spinWheel));
        await tester.tap(find.text(AppStrings.spinWheel));
        await tester.pumpAndSettle();
        expect(
          barricadeController.punishmentType,
          BarricadePunishmentType.spinWheel,
        );

        // 3. Ludo setup screen
        final ludoController = LudoController();
        addTearDown(ludoController.dispose);

        await tester.pumpWidget(
          PlayItApp(
            initialRoute: AppRoutes.ludo,
            ludoController: ludoController,
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.byType(ClaySwitch));
        await tester.tap(find.byType(ClaySwitch));
        await tester.pumpAndSettle();

        expect(ludoController.challengeType, ChallengeType.tod);
        await tester.ensureVisible(find.text(AppStrings.spinWheel));
        await tester.tap(find.text(AppStrings.spinWheel));
        await tester.pumpAndSettle();
        expect(ludoController.challengeType, ChallengeType.spinWheel);
      },
    );

    testWidgets(
      'LudoResultScreen launches SpinWheelPunishmentScreen when challengeType is spinWheel',
      (tester) async {
        final ludoController = LudoController();
        addTearDown(ludoController.dispose);
        final spinController = SpinWheelController(random: Random(3));

        final base = LudoLogic.createInitialState(
          playerNames: const ['Andi', 'Budi'],
          challengesEnabled: true,
          challengeType: ChallengeType.spinWheel,
        );
        final finishedTokens = base.tokens
            .map(
              (t) => t.playerId == 'P1'
                  ? t.copyWith(position: LudoLogic.finishPosition)
                  : t,
            )
            .toList(growable: false);
        ludoController.setGameState(
          base.copyWith(
            tokens: finishedTokens,
            finishOrder: const ['P1'],
            phase: LudoPhase.gameOver,
          ),
        );

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: PlayItApp(
              initialRoute: AppRoutes.ludoResult,
              ludoController: ludoController,
              spinWheelController: spinController,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(LudoStrings.championTitle('Andi')), findsOneWidget);
        await tester.ensureVisible(find.text(ImpostorStrings.proceedToChallenge));
        await tester.tap(find.text(ImpostorStrings.proceedToChallenge));
        await tester.pumpAndSettle();

        // Masuk ke SpinWheelPunishmentScreen untuk Budi
        expect(find.text(SpinWheelStrings.title), findsOneWidget);
        expect(find.text(ImpostorStrings.turnOf('Budi')), findsOneWidget);

        await tester.tap(find.text(SpinWheelStrings.spinButtonLabel));
        await tester.pumpAndSettle();
        await tester.tap(find.text(TodStrings.finishChallengesButton));
        await tester.pumpAndSettle();

        // Kembali ke LudoResultScreen dan tombol Lanjut ke Tantangan sudah selesai
        expect(find.text(LudoStrings.resultTitle), findsOneWidget);
        expect(find.text(ImpostorStrings.proceedToChallenge), findsNothing);
      },
    );

    testWidgets(
      'Impostor ResultScreen navigates to ChallengeSpinWheelScreen when ChallengeType.spinWheel is selected',
      (tester) async {
        final gameController = ImpostorGameController(random: Random(2));
        final spinController = SpinWheelController(random: Random(4));
        gameController.setChallengesEnabled(true);
        gameController.setChallengeType(ChallengeType.spinWheel);
        gameController.startGame(
          const WordPair(
            first: 'Kopi',
            second: 'Teh',
          ),
        );

        // Eliminasi satu player non-MrWhite atau simulasikan hingga ResultScreen via state:
        final impostor = gameController.state.players.firstWhere(
          (p) => p.role == Role.impostor,
        );
        gameController.eliminatePlayer(impostor.id);
        gameController.continueAfterElimination();

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: PlayItApp(
              initialRoute: AppRoutes.impostorResult,
              gameController: gameController,
              spinWheelController: spinController,
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text(ImpostorStrings.proceedToChallenge));
        await tester.tap(find.text(ImpostorStrings.proceedToChallenge));
        await tester.pumpAndSettle();

        expect(find.text(SpinWheelStrings.title), findsOneWidget);
        final losers = gameController.state.challengeQueue;
        for (var i = 0; i < losers.length; i++) {
          expect(
            find.text(ImpostorStrings.turnOf(losers[i].name)),
            findsOneWidget,
          );
          await tester.tap(find.text(SpinWheelStrings.spinButtonLabel));
          await tester.pumpAndSettle();
          final btnLabel = i == losers.length - 1
              ? TodStrings.finishChallengesButton
              : TodStrings.nextLoserButton;
          await tester.tap(find.text(btnLabel));
          await tester.pumpAndSettle();
        }

        expect(find.text(TodStrings.allChallengesDoneTitle), findsOneWidget);
        expect(find.text(ImpostorStrings.playAgainSamePlayers), findsOneWidget);
      },
    );

    testWidgets(
      'Barricade & Hand Slap openPunishment support Spin Wheel punishment flow',
      (tester) async {
        final spinController = SpinWheelController(random: Random(5));
        bool? barricadeResult;
        bool? handSlapResult;

        await tester.pumpWidget(
          MultiProvider(
            providers: [
              ChangeNotifierProvider<SpinWheelController>.value(
                value: spinController,
              ),
              ChangeNotifierProvider<SettingsController>(
                create: (_) => SettingsController(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light(),
              home: MediaQuery(
                data: const MediaQueryData(disableAnimations: true),
                child: Builder(
                  builder: (context) => Scaffold(
                    body: Column(
                      children: [
                        ElevatedButton(
                          onPressed: () async {
                            barricadeResult =
                                await barricade_punishment.openPunishment(
                              context,
                              BarricadePunishmentType.spinWheel,
                              const [
                                BarricadePlayer(
                                  index: 1,
                                  name: 'Citra',
                                  position: GridCoord(8, 4),
                                  startPosition: GridCoord(8, 4),
                                ),
                              ],
                            );
                          },
                          child: const Text('Barricade Spin'),
                        ),
                        ElevatedButton(
                          onPressed: () async {
                            handSlapResult =
                                await hand_slap_punishment.openPunishment(
                              context,
                              hand_slap_punishment.PunishmentType.spinWheel,
                              const [1],
                            );
                          },
                          child: const Text('HandSlap Spin'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Barricade Spin Wheel punishment
        await tester.tap(find.text('Barricade Spin'));
        await tester.pumpAndSettle();
        expect(find.text(ImpostorStrings.turnOf('Citra')), findsOneWidget);
        await tester.tap(find.text(SpinWheelStrings.spinButtonLabel));
        await tester.pumpAndSettle();
        await tester.tap(find.text(TodStrings.finishChallengesButton));
        await tester.pumpAndSettle();
        expect(barricadeResult, isTrue);

        // Hand Slap Spin Wheel punishment
        await tester.tap(find.text('HandSlap Spin'));
        await tester.pumpAndSettle();
        expect(
          find.text(ImpostorStrings.turnOf(HandSlapStrings.playerFullName(2))),
          findsOneWidget,
        );
        await tester.tap(find.text(SpinWheelStrings.spinButtonLabel));
        await tester.pumpAndSettle();
        await tester.tap(find.text(TodStrings.finishChallengesButton));
        await tester.pumpAndSettle();
        expect(handSlapResult, isTrue);
      },
    );
  });
}
