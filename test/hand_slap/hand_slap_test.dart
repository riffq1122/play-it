import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
import 'package:play_it_app/core/strings/app_locale.dart';
import 'package:play_it_app/core/strings/app_strings.dart';
import 'package:play_it_app/core/strings/hand_slap_strings.dart';
import 'package:play_it_app/core/strings/impostor_strings.dart';
import 'package:play_it_app/core/strings/spin_wheel_strings.dart';
import 'package:play_it_app/core/strings/tod_strings.dart';
import 'package:play_it_app/features/hand_slap/controllers/hand_slap_controller.dart';
import 'package:play_it_app/features/hand_slap/hand_slap_punishment.dart';
import 'package:play_it_app/widgets/clay/clay_switch.dart';

Future<void> _playUntilWinner(
  WidgetTester tester,
  HandSlapController controller, {
  required int winnerIndex,
  required int targetScore,
}) async {
  for (var round = 0; round < targetScore; round++) {
    // Tunggu fase bersiap (2-5 detik) selesai hingga isGrabTime == true
    await tester.pump(const Duration(seconds: 6));
    expect(controller.isGrabTime, isTrue);

    controller.onPlayerTap(winnerIndex);
    await tester.pump();

    // Tunggu animasi tarik ikan (160 + 1350ms) + jeda akhir ronde (2000ms) + spawn (50ms)
    await tester.pump(
      HandSlapController.grabExtendDuration +
          HandSlapController.carryFishRetractDuration +
          const Duration(milliseconds: 50),
    );
    await tester.pump(
      HandSlapController.roundEndingPauseDuration +
          HandSlapController.fishSpawnResetDuration +
          const Duration(milliseconds: 50),
    );
  }
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    AppLocale.setSystemLocaleOverrideForTest(() => const Locale('id', 'ID'));
    AppLocale.syncWithSystemLocale();
  });

  tearDown(() {
    AppLocale.setSystemLocaleOverrideForTest(null);
  });

  group('HandSlapController & HandSlapScreen Tests', () {
    test(
      'Waiting phase transitions to Grab phase after 2-5s and handles false start & grab',
      () async {
        final controller = HandSlapController(random: Random(42), targetScore: 2);
        addTearDown(controller.dispose);

        controller.resetGame();
        expect(controller.isWaiting, isTrue);
        expect(controller.isGrabTime, isFalse);

        // False start on Player 0 during waiting phase freezes P0
        controller.onPlayerTap(0);
        expect(controller.isPlayerFrozen(0), isTrue);
        expect(controller.scoreOf(0), 0);
      },
    );

    testWidgets(
      'Starts 4-player mode from setup and supports switching to 2-player mode with rotated top UI',
      (tester) async {
        final controller = HandSlapController(random: Random(1));
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          PlayItApp(
            handSlapController: controller,
            initialRoute: AppRoutes.handslap,
          ),
        );
        await tester.pumpAndSettle();

        // Pilih 4 Pemain lalu mulai permainan
        await tester.tap(find.text('4 Pemain'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Mulai'));
        await tester.tap(find.text('Mulai'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        // 4 corner paws are present
        expect(find.byKey(const ValueKey('paw_4p_tl')), findsOneWidget);
        expect(find.byKey(const ValueKey('paw_4p_tr')), findsOneWidget);
        expect(find.byKey(const ValueKey('paw_4p_bl')), findsOneWidget);
        expect(find.byKey(const ValueKey('paw_4p_br')), findsOneWidget);

        // Top players have RotatedBox(quarterTurns: 2) for 180-degree rotation
        final rotatedBoxes = tester
            .widgetList<RotatedBox>(find.byType(RotatedBox))
            .where((b) => b.quarterTurns == 2)
            .toList();
        expect(rotatedBoxes.length, 2);

        // Switch to 2-player mode
        controller.setPlayerMode(2);
        await tester.pump();

        expect(find.byKey(const ValueKey('paw_2p_top')), findsOneWidget);
        expect(find.byKey(const ValueKey('paw_2p_bottom')), findsOneWidget);
        expect(find.byKey(const ValueKey('paw_4p_tl')), findsNothing);

        // Wait for timer (up to 5 seconds) so isGrabTime becomes true
        await tester.pump(const Duration(seconds: 6));
        expect(controller.isGrabTime, isTrue);
        expect(controller.isWaiting, isFalse);

        // Player 1 taps and wins round 1
        controller.onPlayerTap(1);
        await tester.pump();
        expect(controller.scoreOf(1), 1);
        expect(controller.grabbingPlayer, 1);

        // After full round retract + pause + respawn, returns to Waiting Phase
        await tester.pump(
          HandSlapController.grabExtendDuration +
              HandSlapController.carryFishRetractDuration +
              const Duration(milliseconds: 50),
        );
        await tester.pump(
          HandSlapController.roundEndingPauseDuration +
              HandSlapController.fishSpawnResetDuration +
              const Duration(milliseconds: 50),
        );
        expect(controller.isWaiting, isTrue);
        expect(controller.grabbingPlayer, isNull);

        // Clean up pending timers before test ends
        controller.stopTimers();
      },
    );

    testWidgets(
      'Shows Truth or Dare challenge on result screen when activated in setup and resets after Play Again',
      (tester) async {
        final controller = HandSlapController(random: Random(7));
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          PlayItApp(
            handSlapController: controller,
            initialRoute: AppRoutes.handslap,
          ),
        );
        await tester.pumpAndSettle();

        // Aktifkan tantangan hukuman (default: Truth or Dare)
        final challengeSwitch = find.byType(ClaySwitch);
        await tester.ensureVisible(challengeSwitch);
        await tester.tap(challengeSwitch);
        await tester.pumpAndSettle();
        expect(controller.isPunishmentActive, isTrue);
        expect(controller.punishmentType, PunishmentType.tod);

        // Mulai permainan (default 2 pemain, 5 poin)
        await tester.ensureVisible(find.text('Mulai'));
        await tester.tap(find.text('Mulai'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        await _playUntilWinner(
          tester,
          controller,
          winnerIndex: 0,
          targetScore: 5,
        );

        // Di halaman hasil akhir, bagian Hukuman dan tombol Lanjut ke Tantangan harus muncul
        expect(find.text(HandSlapStrings.winnerTitle(1)), findsOneWidget);
        expect(find.text('Hukuman'), findsOneWidget);
        expect(
          find.text('Penerima hukuman: ${HandSlapStrings.playerFullName(2)}'),
          findsOneWidget,
        );
        expect(find.text(ImpostorStrings.proceedToChallenge), findsOneWidget);

        // Ketuk Lanjut ke Tantangan -> membuka layar Truth or Dare
        await tester.ensureVisible(
          find.text(ImpostorStrings.proceedToChallenge),
        );
        await tester.tap(find.text(ImpostorStrings.proceedToChallenge));
        await tester.pumpAndSettle();
        expect(find.text(TodStrings.title), findsOneWidget);

        // Kembali ke hasil akhir lalu ketuk Main Lagi -> kembali ke setup dengan tantangan reset OFF
        await tester.tap(find.byIcon(Icons.arrow_back_rounded).first);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(HandSlapStrings.playAgain));
        await tester.tap(find.text(HandSlapStrings.playAgain));
        await tester.pumpAndSettle();

        expect(controller.isPunishmentActive, isFalse);
        expect(controller.punishmentType, PunishmentType.tod);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Shows Spin Wheel challenge on result screen when Spin Wheel is selected in setup',
      (tester) async {
        final controller = HandSlapController(random: Random(11));
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          PlayItApp(
            handSlapController: controller,
            initialRoute: AppRoutes.handslap,
          ),
        );
        await tester.pumpAndSettle();

        // Aktifkan tantangan lalu pilih Spin Wheel
        final challengeSwitch = find.byType(ClaySwitch);
        await tester.ensureVisible(challengeSwitch);
        await tester.tap(challengeSwitch);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text(AppStrings.spinWheel));
        await tester.tap(find.text(AppStrings.spinWheel));
        await tester.pumpAndSettle();
        expect(controller.isPunishmentActive, isTrue);
        expect(controller.punishmentType, PunishmentType.spinWheel);

        // Mulai permainan
        await tester.ensureVisible(find.text('Mulai'));
        await tester.tap(find.text('Mulai'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        await _playUntilWinner(
          tester,
          controller,
          winnerIndex: 1,
          targetScore: 5,
        );

        // Pastikan tantangan muncul dan membuka layar Spin Wheel
        expect(find.text('Hukuman'), findsOneWidget);
        expect(find.text(ImpostorStrings.proceedToChallenge), findsOneWidget);

        await tester.ensureVisible(
          find.text(ImpostorStrings.proceedToChallenge),
        );
        await tester.tap(find.text(ImpostorStrings.proceedToChallenge));
        await tester.pumpAndSettle();
        expect(find.text(SpinWheelStrings.title), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
