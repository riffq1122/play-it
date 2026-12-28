import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
import 'package:play_it_app/core/services/app_audio_service.dart';
import 'package:play_it_app/core/strings/app_locale.dart';
import 'package:play_it_app/core/strings/app_strings.dart';
import 'package:play_it_app/core/strings/impostor_strings.dart';
import 'package:play_it_app/core/strings/ludo_strings.dart';
import 'package:play_it_app/features/ludo/logic/ludo_logic.dart';
import 'package:play_it_app/features/ludo/models/ludo_models.dart';
import 'package:play_it_app/features/ludo/providers/ludo_controller.dart';
import 'package:play_it_app/features/ludo/widgets/ludo_board.dart';
import 'package:play_it_app/features/ludo/widgets/ludo_dice_3d.dart';
import 'package:play_it_app/features/ludo/widgets/ludo_player_slot.dart';
import 'package:play_it_app/features/ludo/widgets/ludo_token_piece.dart';
import 'package:play_it_app/widgets/clay/clay_surface.dart';
import 'package:play_it_app/widgets/clay/clay_switch.dart';

class _FakeAudioBackend implements AudioBackend {
  final List<String> playedAssets = <String>[];

  @override
  Future<void> preload(List<String> assetPaths) async {}

  @override
  Future<void> playSfx(String assetPath, double volume) async {
    playedAssets.add(assetPath);
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  setUp(() {
    AppLocale.setSystemLocaleOverrideForTest(() => const Locale('id', 'ID'));
    AppLocale.syncWithSystemLocale();
  });

  tearDown(() {
    AppLocale.setSystemLocaleOverrideForTest(null);
  });

  group('Ludo Upgrade Verification Widget Tests', () {
    testWidgets(
      'LudoController plays whoosh on roll, tick on land, move per step, and victory on finish without double tap SFX',
      (tester) async {
        final backend = _FakeAudioBackend();
        final audioService = AppAudioService(
          backend: backend,
          clock: tester.binding.clock.now,
        );

        final controller = LudoController(
          audioService: audioService,
          mockDiceRolls: [3],
          diceRollDuration: const Duration(milliseconds: 900),
          diceResultHoldDuration: const Duration(milliseconds: 650),
          tokenStepDuration: const Duration(milliseconds: 170),
          yardExitDuration: const Duration(milliseconds: 220),
        );
        addTearDown(controller.dispose);

        controller.setPlayerCount(2);
        controller.startGame();
        expect(backend.playedAssets, equals([SfxType.gameStart.assetPath]));

        controller.setGameState(
          controller.state.copyWith(
            tokens: controller.state.tokens.map((t) {
              if (t.id == 'M1' || t.id == 'M2' || t.id == 'M3') {
                return t.copyWith(position: LudoLogic.finishPosition);
              }
              if (t.id == 'M4') return t.copyWith(position: 54);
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

        backend.playedAssets.clear();

        // Tap dadu -> langsung memutar sfx_whoosh.wav (tanpa double sfx_tap.wav)
        await tester.tap(find.byKey(const ValueKey('active_dice_button')));
        await tester.pump();
        expect(backend.playedAssets, equals([SfxType.whoosh.assetPath]));

        // Dadu mendarat pada 900ms -> memutar sfx_tick.wav
        await tester.pump(const Duration(milliseconds: 900));
        expect(
          backend.playedAssets,
          equals([SfxType.whoosh.assetPath, SfxType.tick.assetPath]),
        );

        // Setelah jeda 650ms selesai -> langkah 1 (54 -> 55) memutar sfx_move.wav
        await tester.pump(const Duration(milliseconds: 660));
        expect(
          backend.playedAssets.where((a) => a == SfxType.move.assetPath).length,
          1,
        );

        // Langkah 2 (55 -> 56)
        await tester.pump(const Duration(milliseconds: 170));
        expect(
          backend.playedAssets.where((a) => a == SfxType.move.assetPath).length,
          2,
        );

        // Langkah 3 (56 -> 57)
        await tester.pump(const Duration(milliseconds: 170));
        expect(
          backend.playedAssets.where((a) => a == SfxType.move.assetPath).length,
          3,
        );

        // Langkah selesai -> M4 masuk finish 57 -> gameOver -> sfx_victory.wav
        await tester.pump(const Duration(milliseconds: 170));
        expect(controller.state.phase, LudoPhase.gameOver);
        expect(backend.playedAssets.last, SfxType.victory.assetPath);

        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'LudoDice3D renders 6 cube faces while spinning and switches to single flat 2D face once settled',
      (tester) async {
        final controller = LudoController(
          mockDiceRolls: [6, 2],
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

        Stack outerDiceStack() {
          final finder = find.descendant(
            of: find.byType(LudoDice3D),
            matching: find.byType(Stack),
          );
          return tester.widget<Stack>(finder.first);
        }

        // Fase roll awal (diam) -> 1 sisi 2D datar
        expect(outerDiceStack().children.length, 1);
        expect(
          outerDiceStack().children.single.key,
          const ValueKey('dice_face_1'),
        );

        // Ketuk dadu, pump 1 frame agar postFrameCallback memulai putaran, lalu pump 100ms -> 6 sisi kubus 3D
        await tester.tap(find.byKey(const ValueKey('active_dice_button')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final spinningStack = outerDiceStack();
        expect(spinningStack.children.length, 6);
        expect(
          find.descendant(
            of: find.byType(LudoDice3D),
            matching: find.byType(Transform),
          ),
          findsNWidgets(6),
        );

        // Selesaikan spin (>900ms dari tick pertama, masih dalam masa jeda diceResultHoldDuration hingga 1550ms) -> 1 sisi 2D datar
        await tester.pump(const Duration(milliseconds: 950));
        expect(controller.state.phase, LudoPhase.animating);
        final holdStack = outerDiceStack();
        expect(holdStack.children.length, 1);
        expect(holdStack.children.single.key, const ValueKey('dice_face_6'));
        expect(
          find.descendant(
            of: find.byType(LudoDice3D),
            matching: find.byType(Transform),
          ),
          findsNothing,
        );

        // Selesaikan sisa masa jeda hold -> masuk fase selectToken -> tetap 1 sisi 2D datar
        await tester.pump(const Duration(milliseconds: 550));
        await tester.pumpAndSettle();
        expect(controller.state.phase, LudoPhase.selectToken);
        final selectStack = outerDiceStack();
        expect(selectStack.children.length, 1);
        expect(selectStack.children.single.key, const ValueKey('dice_face_6'));

        // Gerakkan M1 keluar kandang -> kembali ke fase roll -> tetap 1 sisi 2D datar
        await tester.tap(find.byKey(const ValueKey('board_token_M1')));
        await tester.pumpAndSettle();
        expect(controller.state.phase, LudoPhase.roll);
        final postMoveStack = outerDiceStack();
        expect(postMoveStack.children.length, 1);
        expect(
          postMoveStack.children.single.key,
          const ValueKey('dice_face_6'),
        );
      },
    );

    testWidgets(
      'Stacked tokens (>= 2 on same square, same-color and mixed-color on safe square) pass isHighlighted == true while single tokens pass false',
      (tester) async {
        final controller = LudoController(
          diceRollDuration: Duration.zero,
          diceResultHoldDuration: Duration.zero,
          tokenStepDuration: Duration.zero,
          yardExitDuration: Duration.zero,
        );
        addTearDown(controller.dispose);

        // Gunakan Merah & Hijau agar abs 13 (Start Hijau) menjadi petak aman uji campur warna
        final initial = LudoLogic.createInitialState(
          playerNames: const ['Ani', 'Budi'],
          playerColors: const [LudoColor.red, LudoColor.green],
        );
        controller.setGameState(
          initial.copyWith(
            tokens: initial.tokens.map((t) {
              // Tumpukan sewarna: M1 & M2 di posisi 1 (abs 0)
              if (t.id == 'M1' || t.id == 'M2') return t.copyWith(position: 1);
              // Bidak tunggal: M3 di posisi 5 (abs 4), M4 tetap di kandang (pos 0)
              if (t.id == 'M3') return t.copyWith(position: 5);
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

        LudoTokenPiece pieceFor(String id) {
          return tester.widget<LudoTokenPiece>(
            find.descendant(
              of: find.byKey(ValueKey('board_token_$id')),
              matching: find.byType(LudoTokenPiece),
            ),
          );
        }

        // Tumpukan sewarna >= 2 -> isHighlighted == true & isBlockade == true
        expect(pieceFor('M1').isHighlighted, isTrue);
        expect(pieceFor('M1').isBlockade, isTrue);
        expect(pieceFor('M1').isOnSafeSquare, isTrue);
        expect(pieceFor('M2').isHighlighted, isTrue);
        expect(pieceFor('M2').isBlockade, isTrue);
        expect(pieceFor('M2').isOnSafeSquare, isTrue);

        // Di petak aman (abs 0), shield/aura lingkaran tidak ditampilkan
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('board_token_M1')),
            matching: find.byType(DecoratedBox),
          ),
          findsNothing,
        );

        // Bidak tunggal di lintasan & kandang -> isHighlighted == false
        expect(pieceFor('M3').isHighlighted, isFalse);
        expect(pieceFor('M3').isBlockade, isFalse);
        expect(pieceFor('M4').isHighlighted, isFalse);

        // Pastikan RepaintBoundary + CustomPaint Map Pin terpasang di LudoTokenPiece
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('board_token_M1')),
            matching: find.byType(CustomPaint),
          ),
          findsOneWidget,
        );

        // Sekarang uji tumpukan campur warna di petak aman abs 13:
        // Merah pos 14 -> abs 13; Hijau pos 1 -> abs 13; M2 tunggal di pos 5; H2 tunggal di pos 3
        controller.setGameState(
          controller.state.copyWith(
            tokens: controller.state.tokens.map((t) {
              if (t.id == 'M1') return t.copyWith(position: 14);
              if (t.id == 'H1') return t.copyWith(position: 1);
              if (t.id == 'M2') return t.copyWith(position: 5);
              if (t.id == 'M3') return t.copyWith(position: 0);
              if (t.id == 'H2') return t.copyWith(position: 3);
              return t;
            }).toList(),
          ),
        );
        await tester.pumpAndSettle();

        expect(pieceFor('M1').isHighlighted, isTrue);
        expect(pieceFor('M1').isBlockade, isFalse);
        expect(pieceFor('H1').isHighlighted, isTrue);
        expect(pieceFor('H1').isBlockade, isFalse);
        expect(pieceFor('M2').isHighlighted, isFalse);
        expect(pieceFor('H2').isHighlighted, isFalse);

        final centerM1 = tester.getCenter(
          find.byKey(const ValueKey('board_token_M1')),
        );
        final centerH1 = tester.getCenter(
          find.byKey(const ValueKey('board_token_H1')),
        );
        expect(centerM1, isNot(equals(centerH1)));
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Bone White board and step-by-step walk hop animation run smoothly across frames without exceptions or dangling timers',
      (tester) async {
        final controller = LudoController(
          mockDiceRolls: [3],
          diceRollDuration: const Duration(milliseconds: 900),
          diceResultHoldDuration: const Duration(milliseconds: 650),
          tokenStepDuration: const Duration(milliseconds: 170),
          yardExitDuration: const Duration(milliseconds: 220),
        );
        addTearDown(controller.dispose);
        controller.setPlayerCount(2);
        controller.startGame();
        controller.setGameState(
          controller.state.copyWith(
            tokens: controller.state.tokens.map((t) {
              if (t.id == 'M1') return t.copyWith(position: 1);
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

        // Verifikasi bingkai luar Bone White (0xFFEAE4D7) pada LudoBoard
        final boardSurface = tester.widget<ClaySurface>(
          find.descendant(
            of: find.byType(LudoBoard),
            matching: find.byType(ClaySurface),
          ).first,
        );
        expect(boardSurface.color, const Color(0xFFEAE4D7));

        // Lempar dadu (3) dan selesaikan putaran + jeda -> langkah 1 ke posisi 2
        await tester.tap(find.byKey(const ValueKey('active_dice_button')));
        await tester.pump(const Duration(milliseconds: 900));
        await tester.pump(const Duration(milliseconds: 660));
        expect(controller.state.movingTokenId, 'M1');
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
          2,
        );

        // Di pertengahan langkah (85ms dari 170ms), animasi hop mengangkat dan sedikit memperbesar bidak
        await tester.pump(const Duration(milliseconds: 85));
        final hopFinder = find.byKey(const ValueKey('hop_M1'));
        expect(hopFinder, findsOneWidget);
        final transforms = tester
            .widgetList<Transform>(
              find.descendant(of: hopFinder, matching: find.byType(Transform)),
            )
            .toList();
        expect(transforms.length, 3);
        expect(transforms.any((t) => t.transform.getTranslation().y < 0.0), isTrue);
        expect(transforms.any((t) => t.transform.getMaxScaleOnAxis() > 1.0), isTrue);
        expect(tester.takeException(), isNull);

        // Selesaikan langkah 2 dan 3 hingga mendarat penuh tanpa timer menggantung
        // Key hop_M1 tetap stabil agar subtree & cache GPU tidak dibangun ulang tiap petak
        await tester.pump(const Duration(milliseconds: 170));
        expect(find.byKey(const ValueKey('hop_M1')), findsOneWidget);
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
          3,
        );
        expect(tester.takeException(), isNull);

        await tester.pump(const Duration(milliseconds: 170));
        expect(find.byKey(const ValueKey('hop_M1')), findsOneWidget);
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
          4,
        );
        expect(tester.takeException(), isNull);

        await tester.pump(const Duration(milliseconds: 170));
        await tester.pumpAndSettle();
        expect(controller.isTokenAnimating, isFalse);
        expect(controller.state.movingTokenId, isNull);
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
          4,
        );
        expect(find.byKey(const ValueKey('hop_M1')), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'LudoPlayerSlot displays only enlarged Map Pin logo + 60x60 dice slot without player name text, and LudoBoard scales cleanly at 360px, 768px, and 1280px',
      (tester) async {
        final controller = LudoController(
          diceRollDuration: Duration.zero,
          diceResultHoldDuration: Duration.zero,
          tokenStepDuration: Duration.zero,
          yardExitDuration: Duration.zero,
        );
        addTearDown(controller.dispose);
        controller.setPlayerCount(4);
        controller.startGame();

        for (final width in [360.0, 768.0, 1280.0]) {
          tester.view.physicalSize = Size(width, 900);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() => tester.view.resetPhysicalSize());

          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(size: Size(width, 900)),
              child: PlayItApp(
                key: ValueKey('enlarged_$width'),
                initialRoute: AppRoutes.ludoPlay,
                ludoController: controller,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Nama pemain tidak ditampilkan pada slot pemain di layar permainan
          for (var i = 1; i <= 4; i++) {
            expect(find.text('Pemain $i'), findsNothing);
          }
          expect(find.byType(LudoPlayerSlot), findsNWidgets(4));

          // Slot aktif menampilkan logo bidak 38px + dadu 40px dalam kotak 60x60 tanpa teks nama
          final activeSlot = find.byKey(const ValueKey('player_slot_red'));
          expect(
            find.descendant(of: activeSlot, matching: find.byType(Text)),
            findsNothing,
          );
          final slotToken = tester.widget<LudoTokenPiece>(
            find.descendant(
              of: activeSlot,
              matching: find.byType(LudoTokenPiece),
            ),
          );
          expect(slotToken.size, 38.0);
          final slotDice = tester.widget<LudoDice3D>(
            find.descendant(
              of: activeSlot,
              matching: find.byType(LudoDice3D),
            ),
          );
          expect(slotDice.size, 40.0);
          final diceSlotBoxSize = tester.getSize(
            find.byKey(const ValueKey('active_dice_button')),
          );
          expect(diceSlotBoxSize.width, 60.0);
          expect(diceSlotBoxSize.height, 60.0);

          // Papan Ludo mengisi lebar penuh responsif (maxWidth 620, padding s8 = 8px/sisi)
          final boardRect = tester.getRect(find.byType(LudoBoard));
          final expectedBoardSide = width <= 620.0 ? width - 16.0 : 620.0 - 16.0;
          expect(boardRect.width, closeTo(expectedBoardSide, 0.5));
          expect(boardRect.height, closeTo(expectedBoardSide, 0.5));
          expect(boardRect.center.dx, closeTo(width / 2, 0.5));
          expect(boardRect.left, greaterThanOrEqualTo(0.0));
          expect(boardRect.right, lessThanOrEqualTo(width));

          // Slot kiri & kanan menempel rapi di sudut kiri-kanan sejajar lebar papan
          final blueRect = tester.getRect(
            find.byKey(const ValueKey('player_slot_blue')),
          );
          final redRect = tester.getRect(
            find.byKey(const ValueKey('player_slot_red')),
          );
          expect(blueRect.left, closeTo(boardRect.left, 0.5));
          expect(redRect.right, closeTo(boardRect.right, 0.5));
          expect(blueRect.right, lessThan(redRect.left));
        }

        // Saat ada pemain yang sudah finis, hanya tampil badge ringkas '#1' tanpa nama pemain
        controller.setGameState(
          controller.state.copyWith(finishOrder: const ['P1']),
        );
        await tester.pumpAndSettle();
        expect(find.text('#1'), findsOneWidget);
        expect(find.text('Pemain 1'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });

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

    testWidgets(
      'Captured opponent token animates backward step-by-step to base while playing capture SFX once',
      (tester) async {
        final backend = _FakeAudioBackend();
        final audioService = AppAudioService(
          backend: backend,
          clock: tester.binding.clock.now,
        );

        final controller = LudoController(
          audioService: audioService,
          mockDiceRolls: [3],
          diceRollDuration: Duration.zero,
          diceResultHoldDuration: Duration.zero,
          tokenStepDuration: const Duration(milliseconds: 100),
          yardExitDuration: const Duration(milliseconds: 120),
          captureReturnStepDuration: const Duration(milliseconds: 45),
          captureReturnYardDuration: const Duration(milliseconds: 150),
        );
        addTearDown(controller.dispose);

        controller.setPlayerCount(3);
        controller.startGame();

        // M1 (Merah) di pos 14 (abs 13), H1 (Hijau) di pos 4 (abs 16, bukan safe zone)
        controller.setGameState(
          controller.state.copyWith(
            phase: LudoPhase.roll,
            currentPlayerIndex: 0,
            tokens: controller.state.tokens.map((t) {
              if (t.id == 'M1') return t.copyWith(position: 14);
              if (t.id == 'H1') return t.copyWith(position: 4);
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
        backend.playedAssets.clear();

        // Roll 3 -> hanya M1 valid -> auto-move maju 3 kotak (14 -> 15 -> 16 -> 17 / abs 16)
        expect(controller.rollDice(), 3);
        expect(controller.state.phase, LudoPhase.animating);
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
          15,
        );

        await tester.pump(const Duration(milliseconds: 100));
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
          16,
        );

        await tester.pump(const Duration(milliseconds: 100));
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
          17,
        );
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'H1').position,
          4,
        );

        // Setelah 100ms pendaratan M1 selesai -> H1 termakan:
        // SFX capture berbunyi sekali & H1 langsung mulai mundur (4 -> 3)
        await tester.pump(const Duration(milliseconds: 100));
        expect(controller.state.phase, LudoPhase.animating);
        expect(controller.state.movingTokenId, 'H1');
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'H1').position,
          3,
        );
        expect(
          backend.playedAssets
              .where((a) => a == SfxType.capture.assetPath)
              .length,
          1,
        );
        final moveCountBeforeRetreat = backend.playedAssets
            .where((a) => a == SfxType.move.assetPath)
            .length;
        expect(moveCountBeforeRetreat, 3);

        // +45ms -> H1 mundur ke 2
        await tester.pump(const Duration(milliseconds: 45));
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'H1').position,
          2,
        );

        // +45ms -> H1 mundur ke 1 (petak start Hijau)
        await tester.pump(const Duration(milliseconds: 45));
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'H1').position,
          1,
        );

        // +45ms -> H1 masuk kandang (posisi 0)
        await tester.pump(const Duration(milliseconds: 45));
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'H1').position,
          0,
        );
        expect(controller.state.phase, LudoPhase.animating);

        // +150ms (captureReturnYardDuration) -> selesai, P1 dapat bonus giliran, tidak ada SFX ganda
        await tester.pump(const Duration(milliseconds: 150));
        await tester.pumpAndSettle();
        expect(controller.state.phase, LudoPhase.roll);
        expect(controller.state.currentPlayerIndex, 0);
        expect(controller.state.movingTokenId, isNull);
        expect(
          backend.playedAssets
              .where((a) => a == SfxType.capture.assetPath)
              .length,
          1,
        );
        expect(
          backend.playedAssets.where((a) => a == SfxType.move.assetPath).length,
          moveCountBeforeRetreat,
        );
      },
    );

    testWidgets(
      'semua 16 bidak keluar: memilih 1 bidak tidak menggeser hitbox bidak diam lain dan animasi selesai mulus',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final controller = LudoController(
          diceRollDuration: Duration.zero,
          diceResultHoldDuration: Duration.zero,
          tokenStepDuration: const Duration(milliseconds: 170),
        );
        addTearDown(controller.dispose);
        controller.setPlayerCount(4);
        controller.startGame();

        // Keluarkan seluruh 16 bidak ke lintasan (termasuk beberapa petak bertumpuk)
        final allOutPositions = <String, int>{
          'M1': 1,
          'M2': 5,
          'M3': 9,
          'M4': 14,
          'H1': 1,
          'H2': 5,
          'H3': 10,
          'H4': 15,
          'K1': 1,
          'K2': 5,
          'K3': 12,
          'K4': 18,
          'B1': 1,
          'B2': 5,
          'B3': 11,
          'B4': 20,
        };
        controller.setGameState(
          controller.state.copyWith(
            phase: LudoPhase.selectToken,
            currentPlayerIndex: 0,
            diceValue: 3,
            lastDiceValue: 3,
            tokens: controller.state.tokens
                .map((t) => t.copyWith(position: allOutPositions[t.id] ?? 1))
                .toList(growable: false),
          ),
        );

        await tester.pumpWidget(
          PlayItApp(
            initialRoute: AppRoutes.ludoPlay,
            ludoController: controller,
          ),
        );
        await tester.pumpAndSettle();

        // Rekam posisi hitbox bidak M2 yang diam sebelum M1 dipilih
        final m2RectBefore = tester.getRect(
          find.byKey(const ValueKey('board_token_M2')),
        );

        // Pilih M1 (bergerak dari posisi 1 -> 4)
        await tester.tap(find.byKey(const ValueKey('board_token_M1')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 85));

        // Pastikan hitbox M2 (yang sebelumnya valid) tidak bergeser saat M1 mulai bergerak
        final m2RectDuring = tester.getRect(
          find.byKey(const ValueKey('board_token_M2')),
        );
        expect(m2RectDuring, m2RectBefore);
        expect(find.byKey(const ValueKey('hop_M1')), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Selesaikan seluruh 3 langkah animasi
        await tester.pump(const Duration(milliseconds: 170));
        await tester.pump(const Duration(milliseconds: 170));
        await tester.pump(const Duration(milliseconds: 170));
        await tester.pumpAndSettle();

        expect(controller.isTokenAnimating, isFalse);
        expect(
          controller.state.tokens.firstWhere((t) => t.id == 'M1').position,
          4,
        );
        expect(find.byKey(const ValueKey('hop_M1')), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'LudoGameScreen is fixed (non-scrollable) and fits without overflow across phone and landscape sizes',
      (tester) async {
        final controller = LudoController(
          diceRollDuration: Duration.zero,
          diceResultHoldDuration: Duration.zero,
          tokenStepDuration: Duration.zero,
          yardExitDuration: Duration.zero,
        );
        addTearDown(controller.dispose);
        controller.setPlayerCount(4);
        controller.startGame();

        for (final size in const [
          Size(360, 640),
          Size(390, 844),
          Size(800, 600),
          Size(1280, 900),
        ]) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() => tester.view.resetPhysicalSize());
          addTearDown(() => tester.view.resetDevicePixelRatio());

          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(size: size),
              child: PlayItApp(
                key: ValueKey('fixed_ludo_${size.width}x${size.height}'),
                initialRoute: AppRoutes.ludoPlay,
                ludoController: controller,
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.byType(SingleChildScrollView), findsNothing);
          expect(find.byType(Scrollable), findsNothing);

          final boardBeforeDrag = tester.getRect(find.byType(LudoBoard));
          await tester.drag(find.byType(LudoBoard), const Offset(0, -160));
          await tester.pumpAndSettle();
          final boardAfterDrag = tester.getRect(find.byType(LudoBoard));

          expect(boardAfterDrag, equals(boardBeforeDrag));
          expect(boardAfterDrag.top, greaterThanOrEqualTo(0.0));
          expect(boardAfterDrag.bottom, lessThanOrEqualTo(size.height));
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'LudoBoard is centered vertically and horizontally on each phone screen even with asymmetric safe-area padding',
      (tester) async {
        final controller = LudoController(
          diceRollDuration: Duration.zero,
          diceResultHoldDuration: Duration.zero,
          tokenStepDuration: Duration.zero,
          yardExitDuration: Duration.zero,
        );
        addTearDown(controller.dispose);
        controller.setPlayerCount(4);
        controller.startGame();

        final phoneProfiles = <(Size, EdgeInsets)>[
          (const Size(360, 800), const EdgeInsets.only(top: 36, bottom: 16)),
          (const Size(390, 844), const EdgeInsets.only(top: 47, bottom: 34)),
          (const Size(412, 915), const EdgeInsets.only(top: 40, bottom: 24)),
        ];

        for (final (size, padding) in phoneProfiles) {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() => tester.view.resetPhysicalSize());
          addTearDown(() => tester.view.resetDevicePixelRatio());

          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(size: size, padding: padding),
              child: PlayItApp(
                key: ValueKey('center_ludo_${size.width}x${size.height}'),
                initialRoute: AppRoutes.ludoPlay,
                ludoController: controller,
              ),
            ),
          );
          await tester.pumpAndSettle();

          final boardRect = tester.getRect(find.byType(LudoBoard));
          final topSlotRect = tester.getRect(
            find.byKey(const ValueKey('player_slot_blue')),
          );
          final backBtnRect = tester.getRect(
            find.byIcon(Icons.arrow_back_rounded),
          );

          expect(boardRect.center.dx, closeTo(size.width / 2, 0.5));
          expect(boardRect.center.dy, closeTo(size.height / 2, 0.5));
          expect(topSlotRect.top, greaterThan(backBtnRect.bottom));
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'Multi-token overlapping stack and finished tokens render without overlapping centers or shield aura',
      (tester) async {
        final controller = LudoController(
          diceRollDuration: Duration.zero,
          diceResultHoldDuration: Duration.zero,
          tokenStepDuration: Duration.zero,
          yardExitDuration: Duration.zero,
        );
        addTearDown(controller.dispose);

        final initialState = LudoLogic.createInitialState(
          playerNames: const ['Ani', 'Budi'],
        );

        // Kumpulkan semua bidak di satu petak aman bintang (abs 8)
        const targetAbs = 8;
        final gatheredTokens = initialState.tokens.map((t) {
          final relPos =
              ((targetAbs - t.color.trackOffset + LudoLogic.trackLength) %
                      LudoLogic.trackLength) +
                  1;
          return t.copyWith(position: relPos);
        }).toList(growable: false);

        controller.setGameState(
          initialState.copyWith(
            tokens: List<LudoToken>.unmodifiable(gatheredTokens),
          ),
        );

        await tester.pumpWidget(
          PlayItApp(
            initialRoute: AppRoutes.ludoPlay,
            ludoController: controller,
          ),
        );
        await tester.pumpAndSettle();

        final gatheredCenters = controller.state.tokens
            .map(
              (t) => tester.getCenter(find.byKey(ValueKey('board_token_${t.id}'))),
            )
            .toList();
        for (var i = 0; i < gatheredCenters.length; i++) {
          for (var j = i + 1; j < gatheredCenters.length; j++) {
            expect(
              (gatheredCenters[i] - gatheredCenters[j]).distance,
              greaterThan(1.0),
              reason:
                  'Bidak yang berkumpul di 1 petak tidak boleh menumpuk di titik yang sama',
            );
          }
        }

        // Uji kondisi hampir menang: 3 bidak P1 di finish (57), 1 bidak di (55)
        final nearFinishTokens = initialState.tokens.map((t) {
          if (t.playerId != 'P1') return t;
          return t.copyWith(
            position: t.index == 4 ? 55 : LudoLogic.finishPosition,
          );
        }).toList(growable: false);

        controller.setGameState(
          initialState.copyWith(
            tokens: List<LudoToken>.unmodifiable(nearFinishTokens),
          ),
        );
        await tester.pumpAndSettle();

        final finishedPiece = tester.widget<LudoTokenPiece>(
          find.descendant(
            of: find.byKey(const ValueKey('board_token_M1')),
            matching: find.byType(LudoTokenPiece),
          ),
        );
        final trackPiece = tester.widget<LudoTokenPiece>(
          find.descendant(
            of: find.byKey(const ValueKey('board_token_M4')),
            matching: find.byType(LudoTokenPiece),
          ),
        );
        expect(finishedPiece.size, lessThan(trackPiece.size));
        expect(finishedPiece.isOnSafeSquare, isTrue);
        expect(
          find.descendant(
            of: find.byKey(const ValueKey('board_token_M1')),
            matching: find.byType(DecoratedBox),
          ),
          findsNothing,
        );
        final finishM1 = tester.getCenter(
          find.byKey(const ValueKey('board_token_M1')),
        );
        final finishM2 = tester.getCenter(
          find.byKey(const ValueKey('board_token_M2')),
        );
        final finishM3 = tester.getCenter(
          find.byKey(const ValueKey('board_token_M3')),
        );
        expect((finishM1 - finishM2).distance, greaterThan(1.0));
        expect((finishM2 - finishM3).distance, greaterThan(1.0));
        expect((finishM1 - finishM3).distance, greaterThan(1.0));
      },
    );
  });
}
