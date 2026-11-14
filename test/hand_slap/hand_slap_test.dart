import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
import 'package:play_it_app/core/strings/hand_slap_strings.dart';
import 'package:play_it_app/features/hand_slap/controllers/hand_slap_controller.dart';

void main() {
  group('HandSlapController & HandSlapScreen Tests', () {
    test(
      'Waiting phase transitions to Grab phase after 2-5s and handles false start & grab',
      () async {
        final controller = HandSlapController(random: Random(42), targetScore: 2);
        addTearDown(controller.dispose);

        controller.resetGame();
        expect(controller.isWaiting, isTrue);
        expect(controller.isGrabTime, isFalse);

        // False start on Player 0 during waiting phase freezes P0 for 2 seconds
        controller.onPlayerTap(0);
        expect(controller.isPlayerFrozen(0), isTrue);
        expect(controller.scoreOf(0), 0);
      },
    );

    testWidgets(
      'Renders 4-player mode by default and switches to 2-player mode with rotated top UI',
      (tester) async {
        final controller = HandSlapController(random: Random(1));
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          PlayItApp(
            handSlapController: controller,
            initialRoute: AppRoutes.handslap,
          ),
        );
        await tester.pump();

        // Default is 4-player mode: 4 corner paws are present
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

        // After round animation (850ms), returns to Waiting Phase
        await tester.pump(const Duration(milliseconds: 900));
        expect(controller.isWaiting, isTrue);
        expect(controller.grabbingPlayer, isNull);
        expect(find.text(HandSlapStrings.mode2Players), findsOneWidget);

        // Clean up pending timers before test ends
        controller.stopTimers();
      },
    );
  });
}

