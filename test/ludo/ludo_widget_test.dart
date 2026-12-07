import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
import 'package:play_it_app/core/strings/app_strings.dart';
import 'package:play_it_app/core/strings/impostor_strings.dart';
import 'package:play_it_app/core/strings/ludo_strings.dart';
import 'package:play_it_app/features/ludo/logic/ludo_logic.dart';
import 'package:play_it_app/features/ludo/models/ludo_models.dart';
import 'package:play_it_app/features/ludo/providers/ludo_controller.dart';
import 'package:play_it_app/features/ludo/widgets/ludo_board.dart';
import 'package:play_it_app/features/ludo/widgets/ludo_dice_3d.dart';
import 'package:play_it_app/features/ludo/widgets/ludo_token_piece.dart';
import 'package:play_it_app/widgets/clay/clay_switch.dart';

void main() {
  group('Ludo Setup & Reference Board Widget Tests', () {
    testWidgets(
      'Setup adjusts player fields (2, 3, 4), supports 2-player color choice, omits shuffle/token-style/win-toggle, and supports Tantangan Hukuman',
      (tester) async {
        final controller = LudoController(
          diceRollDuration: Duration.zero,
          diceResultHoldDuration: Duration.zero,
          tokenStepDuration: Duration.zero,
          yardExitDuration: Duration.zero,
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          PlayItApp(
            initialRoute: AppRoutes.ludo,
            ludoController: controller,
          ),
        );
        await tester.pumpAndSettle();

        expect(controller.playerCount, 4);
        expect(
          controller.activeDraftNames,
          equals(['Pemain 1', 'Pemain 2', 'Pemain 3', 'Pemain 4']),
        );
        expect(find.byType(TextField), findsNWidgets(4));

        // Pastikan opsi yang dihapus sudah tidak tampil di halaman Setup
        expect(find.text('Acak urutan'), findsNothing);
        expect(find.text('Gaya bidak'), findsNothing);
        expect(find.text('Polos'), findsNothing);
        expect(find.text('Koin Bintang'), findsNothing);
        expect(find.text('Aturan kemenangan'), findsNothing);
        expect(find.text('Akhiri saat ada juara 1'), findsNothing);

        await tester.tap(find.text('3 Pemain'));
        await tester.pumpAndSettle();
        expect(controller.playerCount, 3);
        expect(find.byType(TextField), findsNWidgets(3));

        await tester.tap(find.text('2 Pemain'));
        await tester.pumpAndSettle();
        expect(controller.playerCount, 2);
        expect(find.byType(TextField), findsNWidgets(2));
        expect(find.text(LudoStrings.pairRedYellow), findsOneWidget);
        expect(find.text(LudoStrings.pairGreenBlue), findsOneWidget);

        await tester.tap(find.text(LudoStrings.pairGreenBlue));
        await tester.pumpAndSettle();
        expect(
          controller.assignedColors,
          equals([LudoColor.green, LudoColor.blue]),
        );

        await tester.tap(find.text(LudoStrings.pairRedYellow));
        await tester.pumpAndSettle();
        expect(
          controller.assignedColors,
          equals([LudoColor.red, LudoColor.yellow]),
        );

        // Validasi nama kosong / panjang / kembar
        await tester.enterText(find.byType(TextField).first, '   ');
        await tester.pumpAndSettle();
        expect(find.text(LudoStrings.nameRequiredError), findsOneWidget);
        expect(controller.canStartGame, isFalse);

        await tester.enterText(
          find.byType(TextField).first,
          'NamaTerlaluPanjangSekali',
        );
        await tester.pumpAndSettle();
        expect(find.text(LudoStrings.nameTooLongError), findsOneWidget);
        expect(controller.canStartGame, isFalse);

        await tester.enterText(find.byType(TextField).at(0), 'Ani');
        await tester.enterText(find.byType(TextField).at(1), '  ANI ');
        await tester.pumpAndSettle();
        expect(find.text(LudoStrings.duplicateNameError), findsNWidgets(2));
        expect(controller.canStartGame, isFalse);

        await tester.enterText(find.byType(TextField).at(1), 'Budi');
        await tester.pumpAndSettle();
        expect(find.text(LudoStrings.duplicateNameError), findsNothing);
        expect(controller.canStartGame, isTrue);

        // Tantangan Hukuman
        expect(controller.challengesEnabled, isFalse);
        final challengeSwitch = find.byType(ClaySwitch);
        expect(challengeSwitch, findsOneWidget);
        await tester.ensureVisible(challengeSwitch);
        await tester.tap(challengeSwitch);
        await tester.pumpAndSettle();
        expect(controller.challengesEnabled, isTrue);
        expect(find.text(AppStrings.truthOrDare), findsOneWidget);
      },
    );

    for (final playerCount in [2, 3, 4]) {
      for (final challengesEnabled in [false, true]) {
        testWidgets(
          'Play 1 full round + continue until last player loses + result punishment for $playerCount players (challenges=$challengesEnabled)',
          (tester) async {
            final controller = LudoController(
              mockDiceRolls: [
                6, // P1 keluar kandang -> bonus lemparan
                4, // P1 maju otomatis di jalur bersama -> giliran pindah ke P2
                ...List<int>.filled(
                  playerCount - 1,
                  3,
                ), // P2..Pn tidak ada langkah -> giliran berputar penuh kembali ke P1
              ],
              diceRollDuration: Duration.zero,
              diceResultHoldDuration: Duration.zero,
              tokenStepDuration: Duration.zero,
              yardExitDuration: Duration.zero,
            );
            addTearDown(controller.dispose);

            controller.setPlayerCount(playerCount);
            controller.setChallengesEnabled(challengesEnabled);

            await tester.pumpWidget(
              PlayItApp(
                initialRoute: AppRoutes.ludo,
                ludoController: controller,
              ),
            );
            await tester.pumpAndSettle();

            await tester.ensureVisible(find.text(LudoStrings.startGameButton));
            await tester.tap(find.text(LudoStrings.startGameButton));
            await tester.pumpAndSettle();

            // Pastikan seluruh LudoTokenPiece tampil dengan Koin Bintang,
            // dan tidak ada subtitle keterangan di bawah nama pada slot pemain
            final gameTokens = tester
                .widgetList<LudoTokenPiece>(find.byType(LudoTokenPiece))
                .toList();
            expect(gameTokens.length, playerCount * 4 + playerCount);
            expect(find.text('Giliran'), findsNothing);
            expect(find.text('Merah'), findsNothing);
            expect(find.text('Kuning'), findsNothing);
            expect(find.text('Tidak ada langkah'), findsNothing);

            // Pastikan tidak ada tombol Ulangi Permainan & papan selalu persegi
            expect(find.byIcon(Icons.replay_rounded), findsNothing);
            final boardSize = tester.getSize(find.byType(LudoBoard));
            expect(boardSize.width, closeTo(boardSize.height, 0.01));

            // Dadu hanya tampil 1 buah (di slot pemain yang sedang giliran: Merah)
            expect(
              find.byKey(const ValueKey('active_dice_button')),
              findsOneWidget,
            );

            // P1 (Merah) mengetuk dadu (mock = 6) -> pilih M1
            await tester.ensureVisible(
              find.byKey(const ValueKey('active_dice_button')),
            );
            await tester.tap(find.byKey(const ValueKey('active_dice_button')));
            await tester.pumpAndSettle();

            expect(controller.state.diceValue, 6);
            expect(controller.state.phase, LudoPhase.selectToken);

            await tester.ensureVisible(
              find.byKey(const ValueKey('board_token_M1')),
            );
            await tester.tap(find.byKey(const ValueKey('board_token_M1')));
            await tester.pumpAndSettle();
            expect(
              controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
              1,
            );

            // Bonus lemparan P1 (mock = 4): M1 otomatis maju ke pos 5, giliran pindah ke P2
            await tester.tap(find.byKey(const ValueKey('active_dice_button')));
            await tester.pumpAndSettle();
            expect(
              controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
              5,
            );
            expect(controller.state.currentPlayerIndex, 1);

            // Setiap pemain lain melempar dadu di slotnya masing-masing (1 putaran penuh)
            for (var p = 1; p < playerCount; p++) {
              expect(controller.state.currentPlayerIndex, p);
              await tester.ensureVisible(
                find.byKey(const ValueKey('active_dice_button')),
              );
              await tester.tap(
                find.byKey(const ValueKey('active_dice_button')),
              );
              await tester.pumpAndSettle();
            }
            expect(controller.state.currentPlayerIndex, 0);

            // Simulasikan P1..P(n-1) tinggal 1 bidak terakhir di pos 53 (butuh 4 untuk finish 57),
            // sehingga permainan terus berlanjut sampai tersisa 1 pemain terakhir (Pemain ke-n).
            final prefixes = ['M', 'H', 'K', 'B'];
            final activePrefixes = controller.state.players
                .map((p) => p.color.symbolPrefix)
                .toList();
            final lastPrefix = activePrefixes.last;

            controller.setGameState(
              controller.state.copyWith(
                tokens: controller.state.tokens.map((t) {
                  if (t.color.symbolPrefix == lastPrefix) {
                    return t.copyWith(position: 0);
                  }
                  if (t.index <= 3) {
                    return t.copyWith(position: LudoLogic.finishPosition);
                  }
                  return t.copyWith(position: 53);
                }).toList(),
              ),
            );
            assert(prefixes.isNotEmpty);

            // Setiap pemain 0..playerCount-2 melempar 4 -> bidak ke-4 masuk finish (57)
            for (var p = 0; p < playerCount - 1; p++) {
              controller.enqueueMockDice([4]);
              await tester.pumpAndSettle();
              await tester.ensureVisible(
                find.byKey(const ValueKey('active_dice_button')),
              );
              await tester.tap(
                find.byKey(const ValueKey('active_dice_button')),
              );
              await tester.pumpAndSettle();

              if (p < playerCount - 2) {
                // Permainan masih berlanjut setelah ada yang selesai lebih dulu
                expect(controller.state.phase, LudoPhase.roll);
              }
            }

            // Setelah tersisa 1 pemain terakhir, pindah ke Layar Hasil Akhir!
            expect(find.text(LudoStrings.resultTitle), findsOneWidget);
            expect(find.text('Juara 1: Pemain 1'), findsOneWidget);

            final lastPlayerName = 'Pemain $playerCount';
            if (challengesEnabled) {
              expect(
                find.text(LudoStrings.punishmentSectionTitle),
                findsOneWidget,
              );
              expect(
                find.text(LudoStrings.punishmentRecipientLabel(lastPlayerName)),
                findsOneWidget,
              );
              expect(
                find.text(ImpostorStrings.proceedToChallenge),
                findsOneWidget,
              );
            } else {
              expect(
                find.text(LudoStrings.punishmentSectionTitle),
                findsNothing,
              );
            }
            expect(tester.takeException(), isNull);
          },
        );
      }
    }

    testWidgets(
      'Responsive board stays centered with square cells and no horizontal clipping at 360px, 768px, and 1280px desktop',
      (tester) async {
        for (final width in [360.0, 768.0, 1280.0]) {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() => tester.view.resetPhysicalSize());

          for (final route in [
            AppRoutes.ludo,
            AppRoutes.ludoPlay,
            AppRoutes.ludoResult,
          ]) {
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(size: Size(width, 900)),
                child: PlayItApp(
                  key: ValueKey('${width}_$route'),
                  initialRoute: route,
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);

            if (route == AppRoutes.ludoPlay) {
              final rect = tester.getRect(find.byType(LudoBoard));
              expect(rect.width, closeTo(rect.height, 0.01));
              expect(rect.center.dx, closeTo(width / 2, 0.5));
              expect(rect.left, greaterThanOrEqualTo(0.0));
              expect(rect.right, lessThanOrEqualTo(width));
            }
          }
        }
      },
    );

    testWidgets(
      'Stacked tokens on the same square render with distinct offsets in Koin Bintang style',
      (tester) async {
        final controller = LudoController(
          diceRollDuration: Duration.zero,
          diceResultHoldDuration: Duration.zero,
          tokenStepDuration: Duration.zero,
          yardExitDuration: Duration.zero,
        );
        addTearDown(controller.dispose);
        controller.setPlayerCount(2);
        controller.startGame();
        controller.setGameState(
          controller.state.copyWith(
            tokens: controller.state.tokens.map((t) {
              if (t.id == 'M1' || t.id == 'M2') {
                return t.copyWith(position: 1);
              }
              return t;
            }).toList(),
          ),
        );

        await tester.pumpWidget(
          PlayItApp(
            initialRoute: AppRoutes.ludoPlay,
            ludoController: controller,
          ),
        );
        await tester.pumpAndSettle();

        final centerM1 = tester.getCenter(
          find.byKey(const ValueKey('board_token_M1')),
        );
        final centerM2 = tester.getCenter(
          find.byKey(const ValueKey('board_token_M2')),
        );
        expect(centerM1, isNot(equals(centerM2)));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      '3D Dice holds result for diceResultHoldDuration after spin, preserves lastDiceValue for next player, and animates token step-by-step across squares',
      (tester) async {
        final controller = LudoController(
          mockDiceRolls: [
            6, // P1 keluar ke pos 1
            3, // P1 otomatis maju step-by-step: 1 -> 2 -> 3 -> 4, lalu pindah ke P2
            5, // P2 tidak ada langkah -> tahan hasil 5 -> pindah balik ke P1 dengan dadu tetap menampilkan 5!
          ],
          diceRollDuration: const Duration(milliseconds: 900),
          diceResultHoldDuration: const Duration(milliseconds: 650),
          tokenStepDuration: const Duration(milliseconds: 170),
          yardExitDuration: const Duration(milliseconds: 220),
        );
        addTearDown(controller.dispose);
        controller.setPlayerCount(2);
        controller.startGame();

        await tester.pumpWidget(
          PlayItApp(
            initialRoute: AppRoutes.ludoPlay,
            ludoController: controller,
          ),
        );
        await tester.pumpAndSettle();

        Key? frontRenderedFaceKey() {
          final diceStackFinder = find.descendant(
            of: find.byType(LudoDice3D),
            matching: find.byType(Stack),
          );
          final outerStack = tester.widget<Stack>(diceStackFinder.first);
          return outerStack.children.last.key;
        }

        // 1. P1 menekan dadu (mock = 6)
        await tester.tap(find.byKey(const ValueKey('active_dice_button')));
        await tester.pump(const Duration(milliseconds: 900));

        // Tepat setelah dadu berhenti berputar (900ms): masuk masa JEDA 650ms!
        // Fase masih ANIMATING (input terkunci) dan dadu sudah memperlihatkan angka 6.
        expect(controller.state.phase, LudoPhase.animating);
        expect(frontRenderedFaceKey(), equals(const ValueKey('dice_face_6')));
        expect(controller.rollDice(), isNull);

        await tester.pump(const Duration(milliseconds: 400));
        expect(controller.state.phase, LudoPhase.animating);

        // Setelah jeda 650ms selesai -> masuk SELECT_TOKEN
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        expect(controller.state.phase, LudoPhase.selectToken);

        // Ketuk M1 -> keluar dari kandang (220ms) ke posisi 1
        await tester.tap(find.byKey(const ValueKey('board_token_M1')));
        await tester.pump(const Duration(milliseconds: 50));
        expect(controller.state.phase, LudoPhase.animating);
        expect(controller.state.movingTokenId, 'M1');
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
          1,
        );
        await tester.pump(const Duration(milliseconds: 220));
        await tester.pumpAndSettle();
        expect(controller.state.phase, LudoPhase.roll);
        expect(controller.state.currentPlayerIndex, 0);

        // 2. P1 lempar bonus (mock = 3): putar 900ms + jeda 650ms -> M1 maju bertahap 1 -> 2 -> 3 -> 4!
        await tester.tap(find.byKey(const ValueKey('active_dice_button')));
        await tester.pump(const Duration(milliseconds: 900));
        expect(controller.state.phase, LudoPhase.animating);
        expect(frontRenderedFaceKey(), equals(const ValueKey('dice_face_3')));

        // Selesaikan jeda 650ms -> langkah pertama ke posisi 2
        await tester.pump(const Duration(milliseconds: 660));
        expect(controller.state.phase, LudoPhase.animating);
        expect(controller.state.movingTokenId, 'M1');
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
          2,
        );

        // +170ms -> langkah kedua ke posisi 3
        await tester.pump(const Duration(milliseconds: 170));
        expect(controller.state.phase, LudoPhase.animating);
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
          3,
        );

        // +170ms -> langkah ketiga ke posisi 4
        await tester.pump(const Duration(milliseconds: 170));
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
          4,
        );

        // +170ms -> langkah selesai, giliran pindah ke P2, dan dadu di slot P2 TETAP menampilkan 3 (tidak auto 1)!
        await tester.pump(const Duration(milliseconds: 170));
        await tester.pumpAndSettle();
        expect(controller.state.phase, LudoPhase.roll);
        expect(controller.state.currentPlayerIndex, 1);
        expect(controller.state.lastDiceValue, 3);
        expect(frontRenderedFaceKey(), equals(const ValueKey('dice_face_3')));

        // 3. P2 melempar 5 (tidak ada langkah): putar 900ms + jeda 650ms -> pindah ke P1 dengan dadu tetap 5!
        await tester.tap(find.byKey(const ValueKey('active_dice_button')));
        await tester.pump(const Duration(milliseconds: 900));
        expect(controller.state.phase, LudoPhase.animating);
        expect(controller.state.currentPlayerIndex, 1);
        expect(frontRenderedFaceKey(), equals(const ValueKey('dice_face_5')));

        // Masih di giliran P2 selama masa jeda 650ms agar P2 sempat melihat angka 5
        await tester.pump(const Duration(milliseconds: 400));
        expect(controller.state.currentPlayerIndex, 1);

        // Setelah jeda selesai -> pindah ke P1, dan dadu di slot P1 tetap menampilkan 5!
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pumpAndSettle();
        expect(controller.state.currentPlayerIndex, 0);
        expect(controller.state.lastDiceValue, 5);
        expect(frontRenderedFaceKey(), equals(const ValueKey('dice_face_5')));
      },
    );
  });
}
