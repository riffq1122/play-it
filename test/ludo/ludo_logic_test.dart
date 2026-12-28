import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/core/services/app_audio_service.dart';
import 'package:play_it_app/core/strings/ludo_strings.dart';
import 'package:play_it_app/features/ludo/logic/ludo_logic.dart';
import 'package:play_it_app/features/ludo/models/ludo_board_data.dart';
import 'package:play_it_app/features/ludo/models/ludo_models.dart';
import 'package:play_it_app/features/ludo/providers/ludo_controller.dart';
import 'package:play_it_app/features/ludo/widgets/ludo_dice_3d.dart';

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
  group('LudoController SFX Unit Tests', () {
    test(
      'plays gameStart, whoosh, move, star, capture, and victory SFX on corresponding actions',
      () {
        var now = DateTime(2026, 1, 1);
        final backend = _FakeAudioBackend();
        final audioService = AppAudioService(
          backend: backend,
          clock: () {
            now = now.add(const Duration(seconds: 1));
            return now;
          },
        );

        final controller = LudoController(
          audioService: audioService,
          mockDiceRolls: [6, 3, 4, 1, 1],
          diceRollDuration: Duration.zero,
          diceResultHoldDuration: Duration.zero,
          tokenStepDuration: Duration.zero,
          yardExitDuration: Duration.zero,
        );
        addTearDown(controller.dispose);

        controller.setPlayerCount(3);
        controller.startGame();
        expect(backend.playedAssets, equals([SfxType.gameStart.assetPath]));

        // Roll 6 -> whoosh; memanggil rollDice lagi saat selectToken tidak memutar whoosh
        backend.playedAssets.clear();
        expect(controller.rollDice(), 6);
        expect(controller.rollDice(), isNull);
        expect(backend.playedAssets, equals([SfxType.whoosh.assetPath]));

        // Keluarkan M1 ke petak start (abs 0 = safe zone) -> move + star (safe zone SFX)
        expect(controller.selectToken('M1'), isTrue);
        expect(
          backend.playedAssets,
          equals([
            SfxType.whoosh.assetPath,
            SfxType.move.assetPath,
            SfxType.star.assetPath,
          ]),
        );

        // Setup M1 di pos 11 (abs 10) -> roll 3 mendarat di pos 14 (abs 13 = petak start safe zone) -> whoosh, move, star
        controller.setGameState(
          controller.state.copyWith(
            phase: LudoPhase.roll,
            currentPlayerIndex: 0,
            tokens: controller.state.tokens.map((t) {
              if (t.id == 'M1') return t.copyWith(position: 11);
              return t;
            }).toList(),
          ),
        );
        backend.playedAssets.clear();
        expect(controller.rollDice(forcedDice: 3), 3);
        expect(
          backend.playedAssets,
          equals([
            SfxType.whoosh.assetPath,
            SfxType.move.assetPath,
            SfxType.star.assetPath,
          ]),
        );

        // Setup M1 di pos 6 (abs 5) -> roll 3 mendarat di pos 9 (abs 8 = petak bintang) -> whoosh, move, star
        controller.setGameState(
          controller.state.copyWith(
            phase: LudoPhase.roll,
            currentPlayerIndex: 0,
            tokens: controller.state.tokens.map((t) {
              if (t.id == 'M1') return t.copyWith(position: 6);
              return t;
            }).toList(),
          ),
        );
        backend.playedAssets.clear();
        expect(controller.rollDice(), 3);
        expect(
          backend.playedAssets,
          equals([
            SfxType.whoosh.assetPath,
            SfxType.move.assetPath,
            SfxType.star.assetPath,
          ]),
        );

        // Setup M1 di pos 12 (abs 11) dan H1 di pos 3 Hijau (abs 15, bukan petak aman)
        controller.setGameState(
          controller.state.copyWith(
            phase: LudoPhase.roll,
            currentPlayerIndex: 0,
            tokens: controller.state.tokens.map((t) {
              if (t.id == 'M1') return t.copyWith(position: 12);
              if (t.id == 'H1') return t.copyWith(position: 3);
              return t;
            }).toList(),
          ),
        );

        // Roll 4 -> hanya M1 valid -> auto-move menangkap H1 -> whoosh, move, capture
        backend.playedAssets.clear();
        expect(controller.rollDice(), 4);
        expect(
          backend.playedAssets,
          equals([
            SfxType.whoosh.assetPath,
            SfxType.move.assetPath,
            SfxType.capture.assetPath,
          ]),
        );

        // Setup P1 (Merah) 1 langkah menuju finish sementara P2 & P3 masih aktif
        controller.setGameState(
          controller.state.copyWith(
            phase: LudoPhase.roll,
            currentPlayerIndex: 0,
            tokens: controller.state.tokens.map((t) {
              if (t.id == 'M1' || t.id == 'M2' || t.id == 'M3') {
                return t.copyWith(position: LudoLogic.finishPosition);
              }
              if (t.id == 'M4') return t.copyWith(position: 56);
              if (t.id == 'H1' || t.id == 'H2' || t.id == 'H3') {
                return t.copyWith(position: LudoLogic.finishPosition);
              }
              if (t.id == 'H4') return t.copyWith(position: 56);
              if (t.id == 'K1') return t.copyWith(position: 10);
              return t;
            }).toList(),
          ),
        );

        // P1 finish -> game masih lanjut, namun victory SFX berbunyi
        backend.playedAssets.clear();
        expect(controller.rollDice(), 1);
        expect(controller.state.finishOrder, equals(['P1']));
        expect(controller.state.phase, LudoPhase.roll);
        expect(
          backend.playedAssets,
          equals([
            SfxType.whoosh.assetPath,
            SfxType.move.assetPath,
            SfxType.victory.assetPath,
          ]),
        );

        // P2 (Hijau) finish -> gameOver -> victory SFX berbunyi lagi
        backend.playedAssets.clear();
        expect(controller.rollDice(), 1);
        expect(controller.state.phase, LudoPhase.gameOver);
        expect(
          backend.playedAssets,
          equals([
            SfxType.whoosh.assetPath,
            SfxType.move.assetPath,
            SfxType.victory.assetPath,
          ]),
        );

        backend.playedAssets.clear();
        controller.restartSamePlayers();
        expect(backend.playedAssets, equals([SfxType.gameStart.assetPath]));
      },
    );
  });

  group('Ludo Pure Logic Unit Tests', () {
    test('rollDice produces uniform integers in range 1..6', () {
      final rng = Random(42);
      final seen = <int>{};
      for (var i = 0; i < 100; i++) {
        final value = LudoLogic.rollDice(rng);
        expect(value, inInclusiveRange(1, 6));
        seen.add(value);
      }
      expect(seen, equals({1, 2, 3, 4, 5, 6}));
    });

    test('Color assignment for 4, 3, and 2 players (Merah-Kuning / Hijau-Biru)', () {
      expect(
        LudoLogic.assignColorsForPlayerCount(4),
        equals([
          LudoColor.red,
          LudoColor.green,
          LudoColor.yellow,
          LudoColor.blue,
        ]),
      );
      expect(
        LudoLogic.assignColorsForPlayerCount(3),
        equals([LudoColor.red, LudoColor.green, LudoColor.yellow]),
      );
      expect(
        LudoLogic.assignColorsForPlayerCount(
          2,
          twoPlayerPair: TwoPlayerColorPair.redYellow,
        ),
        equals([LudoColor.red, LudoColor.yellow]),
      );
      expect(
        LudoLogic.assignColorsForPlayerCount(
          2,
          twoPlayerPair: TwoPlayerColorPair.greenBlue,
        ),
        equals([LudoColor.green, LudoColor.blue]),
      );
    });

    test('Absolute track position formula (offset + pos - 1) mod 52', () {
      // Merah (offset 0): pos 1 -> 0, pos 51 -> 50
      expect(LudoLogic.getAbsoluteTrackPosition(LudoColor.red, 0), isNull);
      expect(LudoLogic.getAbsoluteTrackPosition(LudoColor.red, 1), 0);
      expect(LudoLogic.getAbsoluteTrackPosition(LudoColor.red, 51), 50);
      expect(LudoLogic.getAbsoluteTrackPosition(LudoColor.red, 52), isNull);

      // Hijau (offset 13): pos 1 -> 13, pos 51 -> 11
      expect(LudoLogic.getAbsoluteTrackPosition(LudoColor.green, 1), 13);
      expect(LudoLogic.getAbsoluteTrackPosition(LudoColor.green, 51), 11);

      // Kuning (offset 26): pos 1 -> 26, pos 51 -> 24
      expect(LudoLogic.getAbsoluteTrackPosition(LudoColor.yellow, 1), 26);
      expect(LudoLogic.getAbsoluteTrackPosition(LudoColor.yellow, 51), 24);

      // Biru (offset 39): pos 1 -> 39, pos 51 -> 37
      expect(LudoLogic.getAbsoluteTrackPosition(LudoColor.blue, 1), 39);
      expect(LudoLogic.getAbsoluteTrackPosition(LudoColor.blue, 51), 37);
    });

    test('Keluar kandang hanya saat dadu = 6 & memberi bonus lemparan', () {
      var state = LudoLogic.createInitialState(
        playerNames: const ['Ani', 'Budi'],
      );

      // Dadu 1..5 tidak bisa mengeluarkan bidak dari kandang (posisi 0)
      for (var d = 1; d <= 5; d++) {
        expect(LudoLogic.getValidMoves(state, d), isEmpty);
      }

      // Saat tidak ada langkah valid, giliran berpindah ke pemain berikutnya
      final afterNoMove = LudoLogic.applyDiceRoll(state, 4);
      expect(afterNoMove.currentPlayerIndex, 1);
      expect(afterNoMove.lastStatusMessage, LudoStrings.noValidMovesMessage);

      // Dadu = 6 dapat mengeluarkan bidak ke posisi 1 dan memberi lemparan bonus
      state = LudoLogic.applyDiceRoll(state, 6);
      expect(state.phase, LudoPhase.selectToken);
      expect(LudoLogic.getValidMoves(state, 6).length, 4);

      state = LudoLogic.applyMove(state, 'M1', 6);
      final m1 = state.tokens.firstWhere((t) => t.id == 'M1');
      expect(m1.position, 1);
      expect(m1.absolutePosition, 0);
      // Giliran tetap pada pemain 0 (bonus lemparan karena dadu = 6)
      expect(state.currentPlayerIndex, 0);
      expect(state.phase, LudoPhase.roll);
      expect(state.consecutiveSixes, 1);
    });

    test('Aturan tiga 6 berturut-turut membatalkan lemparan ke-3 dan memindah giliran', () {
      var state = LudoLogic.createInitialState(
        playerNames: const ['Ani', 'Budi'],
      );

      // Lemparan 6 pertama -> M1 keluar ke posisi 1
      state = LudoLogic.applyDiceRoll(state, 6);
      state = LudoLogic.applyMove(state, 'M1', 6);
      expect(state.currentPlayerIndex, 0);
      expect(state.consecutiveSixes, 1);

      // Lemparan 6 kedua -> M1 maju ke posisi 7
      state = LudoLogic.applyDiceRoll(state, 6);
      state = LudoLogic.applyMove(state, 'M1', 6);
      expect(state.currentPlayerIndex, 0);
      expect(state.consecutiveSixes, 2);
      expect(state.tokens.firstWhere((t) => t.id == 'M1').position, 7);

      // Lemparan 6 ketiga -> dibatalkan, M1 tetap di posisi 7, giliran pindah ke Budi (index 1)
      state = LudoLogic.applyDiceRoll(state, 6);
      expect(state.currentPlayerIndex, 1);
      expect(state.consecutiveSixes, 0);
      expect(state.phase, LudoPhase.roll);
      expect(state.tokens.firstWhere((t) => t.id == 'M1').position, 7);
      expect(state.lastStatusMessage, LudoStrings.threeSixesMessage);
    });

    test('Capture (menangkap bidak lawan) mengembalikan lawan ke kandang dan memberi bonus giliran', () {
      var state = LudoLogic.createInitialState(
        playerNames: const ['Ani', 'Budi'],
        playerColors: const [LudoColor.red, LudoColor.green],
      );

      // Tempatkan M1 di posisi 12 (abs 11) dan H1 di posisi 3 (abs 13 + 3 - 1 = 15, bukan petak aman)
      state = state.copyWith(
        tokens: state.tokens.map((t) {
          if (t.id == 'M1') return t.copyWith(position: 12); // abs 11
          if (t.id == 'H1') return t.copyWith(position: 3); // abs 15
          return t;
        }).toList(),
      );

      // Ani (Merah) melempar 4 -> M1 maju dari pos 12 ke pos 16 (abs 15), menangkap H1!
      state = LudoLogic.applyDiceRoll(state, 4);
      state = LudoLogic.applyMove(state, 'M1', 4);

      final m1 = state.tokens.firstWhere((t) => t.id == 'M1');
      final h1 = state.tokens.firstWhere((t) => t.id == 'H1');

      expect(m1.position, 16);
      expect(m1.absolutePosition, 15);
      expect(h1.position, 0); // H1 kembali ke kandang!
      expect(state.currentPlayerIndex, 0); // Ani mendapat bonus lemparan!
      expect(state.phase, LudoPhase.roll);
      expect(state.lastStatusMessage, LudoStrings.bonusRollMessage);
    });

    test('Petak aman (0, 8, 13, 21, 26, 34, 39, 47): bidak lawan tidak bisa ditangkap & berbagi petak', () {
      var state = LudoLogic.createInitialState(
        playerNames: const ['Ani', 'Budi'],
        playerColors: const [LudoColor.red, LudoColor.green],
      );

      // Tempatkan M1 di posisi 6 (abs 5) dan H1 di petak aman bintang abs 8 (untuk Hijau?
      // atau tempatkan H1 di petak start Hijau pos 1 = abs 13, dan M1 di pos 11 = abs 10).
      state = state.copyWith(
        tokens: state.tokens.map((t) {
          if (t.id == 'M1') return t.copyWith(position: 11); // abs 10
          if (t.id == 'H1') return t.copyWith(position: 1); // abs 13 (Petak Aman Start Hijau)
          return t;
        }).toList(),
      );

      // Ani melempar 3 -> M1 mendarat di pos 14 (abs 13, petak aman!)
      state = LudoLogic.applyDiceRoll(state, 3);
      state = LudoLogic.applyMove(state, 'M1', 3);

      final m1 = state.tokens.firstWhere((t) => t.id == 'M1');
      final h1 = state.tokens.firstWhere((t) => t.id == 'H1');

      expect(m1.absolutePosition, 13);
      expect(h1.absolutePosition, 13); // Berbagi petak aman, H1 tidak tertangkap!
      expect(state.currentPlayerIndex, 1); // Tidak ada bonus capture, giliran pindah ke Budi
    });

    test('Blokade: >= 2 bidak lawan sewarna di satu petak tidak bisa ditangkap dan tidak bisa dilewati', () {
      var state = LudoLogic.createInitialState(
        playerNames: const ['Ani', 'Budi'],
        playerColors: const [LudoColor.red, LudoColor.green],
      );

      // Bentuk blokade Hijau (H1 & H2) di pos 3 Hijau (abs 15)
      // Tempatkan M1 di pos 13 Merah (abs 12)
      state = state.copyWith(
        tokens: state.tokens.map((t) {
          if (t.id == 'M1') return t.copyWith(position: 13); // abs 12
          if (t.id == 'H1' || t.id == 'H2') return t.copyWith(position: 3); // abs 15
          return t;
        }).toList(),
      );

      // Dadu 2 -> M1 ke pos 15 (abs 14, sebelum blokade) -> VALID
      expect(LudoLogic.getValidMoves(state, 2).map((t) => t.id), contains('M1'));

      // Dadu 3 -> M1 mendarat tepat di blokade abs 15 -> TIDAK VALID
      expect(LudoLogic.getValidMoves(state, 3), isEmpty);

      // Dadu 4 atau 5 -> M1 melewati blokade di abs 15 -> TIDAK VALID
      expect(LudoLogic.getValidMoves(state, 4), isEmpty);
      expect(LudoLogic.getValidMoves(state, 5), isEmpty);
    });

    test('Petak aman (start/bintang) tidak membentuk blokade sehingga lawan tetap bisa lewat', () {
      var state = LudoLogic.createInitialState(
        playerNames: const ['Merah', 'Hijau', 'Kuning', 'Biru'],
        playerColors: const [
          LudoColor.red,
          LudoColor.green,
          LudoColor.yellow,
          LudoColor.blue,
        ],
      );

      // Giliran Biru (index 3), dua bidak Kuning menumpuk di Start Kuning (pos 1 -> abs 26)
      // Bidak Biru B1 berada di pos 38 (abs 24, 2 langkah sebelum Start Kuning)
      state = state.copyWith(
        currentPlayerIndex: 3,
        tokens: state.tokens.map((t) {
          if (t.id == 'B1') return t.copyWith(position: 38); // abs 24
          if (t.id == 'K1' || t.id == 'K2') return t.copyWith(position: 1); // abs 26
          return t;
        }).toList(),
      );

      // Dadu 3 -> B1 melewati Start Kuning (abs 26) menuju abs 27 (pos 41) -> VALID
      final validMoves = LudoLogic.getValidMoves(state, 3);
      expect(validMoves.map((t) => t.id), contains('B1'));

      state = LudoLogic.applyDiceRoll(state, 3);
      state = LudoLogic.applyMove(state, 'B1', 3);
      expect(state.tokens.firstWhere((t) => t.id == 'B1').position, 41);
    });

    test('Finish dengan angka tepat (posisi 57) dan bonus lemparan saat masuk finish', () {
      var state = LudoLogic.createInitialState(
        playerNames: const ['Ani', 'Budi'],
      );

      // Tempatkan M1 di lajur akhir posisi 55 (butuh angka tepat 2 untuk ke 57)
      // dan M2 di posisi 10
      state = state.copyWith(
        tokens: state.tokens.map((t) {
          if (t.id == 'M1') return t.copyWith(position: 55);
          if (t.id == 'M2') return t.copyWith(position: 10);
          return t;
        }).toList(),
      );

      // Jika dadu = 3, M1 melebihi 57 (55 + 3 = 58) sehingga M1 tidak valid, hanya M2 yang valid
      final validFor3 = LudoLogic.getValidMoves(state, 3);
      expect(validFor3.map((t) => t.id), equals(['M2']));

      // Jika dadu = 2, M1 tepat mencapai 57 (finish) dan memberi bonus lemparan!
      state = LudoLogic.applyDiceRoll(state, 2);
      state = LudoLogic.applyMove(state, 'M1', 2);

      final m1After = state.tokens.firstWhere((t) => t.id == 'M1');
      expect(m1After.position, 57);
      expect(m1After.isFinished, isTrue);
      // Ani mendapat bonus lemparan karena M1 masuk finish
      expect(state.currentPlayerIndex, 0);
      expect(state.phase, LudoPhase.roll);

      // Bidak yang sudah finish tidak bisa digerakkan lagi
      expect(
        LudoLogic.getValidMoves(state, 1).map((t) => t.id),
        isNot(contains('M1')),
      );
    });

    test('Kemenangan dan perpindahan giliran melewati pemain yang sudah selesai hingga tersisa 1 pemain', () {
      // 3 Pemain: Ani (Merah), Budi (Hijau), Cici (Kuning)
      var state = LudoLogic.createInitialState(
        playerNames: const ['Ani', 'Budi', 'Cici'],
      );
      expect(state.lastDiceValue, 1);

      // Ani sudah punya 3 bidak di finish (57) dan M4 di posisi 56 (butuh dadu 1)
      // Budi sudah punya 3 bidak di finish (57) dan H4 di posisi 55 (butuh dadu 2)
      state = state.copyWith(
        tokens: state.tokens.map((t) {
          if (t.id == 'M1' || t.id == 'M2' || t.id == 'M3') {
            return t.copyWith(position: 57);
          }
          if (t.id == 'M4') return t.copyWith(position: 56);
          if (t.id == 'H1' || t.id == 'H2' || t.id == 'H3') {
            return t.copyWith(position: 57);
          }
          if (t.id == 'H4') return t.copyWith(position: 55);
          if (t.id == 'K1') return t.copyWith(position: 10);
          return t;
        }).toList(),
      );

      // Ani melempar 1 -> M4 masuk finish -> Ani menjadi Juara 1 (P1 di finishOrder)
      state = LudoLogic.applyDiceRoll(state, 1);
      state = LudoLogic.applyMove(state, 'M4', 1);

      expect(state.finishOrder, equals(['P1']));
      expect(state.phase, LudoPhase.roll); // Permainan berlanjut untuk Budi & Cici!
      expect(state.currentPlayerIndex, 1); // Giliran pindah ke Budi
      expect(state.lastDiceValue, 1);

      // Budi jalan (dadu 3 -> H4 tidak valid karena > 57, tidak ada bidak lain -> Tidak ada langkah)
      // lalu giliran pindah ke Cici (index 2), dan lastDiceValue tetap 3!
      state = LudoLogic.applyDiceRoll(state, 3);
      expect(state.currentPlayerIndex, 2);
      expect(state.lastDiceValue, 3);

      // Cici jalan (dadu 2 -> K1 ke 12) -> giliran melewati Ani (index 0 yang sudah selesai)
      // dan langsung kembali ke Budi (index 1), dengan lastDiceValue = 2!
      state = LudoLogic.applyDiceRoll(state, 2);
      state = LudoLogic.applyMove(state, 'K1', 2);
      expect(state.currentPlayerIndex, 1);
      expect(state.lastDiceValue, 2);

      // Budi melempar 2 -> H4 masuk finish -> tersisa 1 pemain (Cici / P3) -> GAME_OVER!
      state = LudoLogic.applyDiceRoll(state, 2);
      state = LudoLogic.applyMove(state, 'H4', 2);
      expect(state.phase, LudoPhase.gameOver);
      expect(state.finishOrder, equals(['P1', 'P2', 'P3']));
    });

    test('LudoBoardData maps rotated clockwise layout accurately without cell overlap', () {
      // Biru kiri-atas, Merah kanan-atas, Hijau kanan-bawah, Kuning kiri-bawah
      expect(LudoBoardData.yardOrigins[LudoColor.blue], equals((0, 0)));
      expect(LudoBoardData.yardOrigins[LudoColor.red], equals((0, 9)));
      expect(LudoBoardData.yardOrigins[LudoColor.green], equals((9, 9)));
      expect(LudoBoardData.yardOrigins[LudoColor.yellow], equals((9, 0)));

      // 52 petak jalur bersama unik dan bersebelahan searah jarum jam
      expect(LudoBoardData.sharedTrackCoordinates.length, 52);
      expect(LudoBoardData.sharedTrackCoordinates.toSet().length, 52);

      // Verifikasi setiap langkah pada jalur bersama bersebelahan ortogonal (jarak 1),
      // dan menyudut diagonal (|dr|==1 && |dc|==1) tepat pada 4 siku dalam salib {4, 17, 30, 43}
      const innerCornerSteps = {4, 17, 30, 43};
      for (var i = 0; i < 52; i++) {
        final (r1, c1) = LudoBoardData.sharedTrackCoordinates[i];
        final (r2, c2) = LudoBoardData.sharedTrackCoordinates[(i + 1) % 52];
        final dr = (r1 - r2).abs();
        final dc = (c1 - c2).abs();
        if (innerCornerSteps.contains(i)) {
          expect(dr, 1, reason: 'Inner corner $i row delta');
          expect(dc, 1, reason: 'Inner corner $i col delta');
        } else {
          expect(
            dr + dc,
            1,
            reason: 'Track step $i -> ${(i + 1) % 52} must be orthogonally adjacent',
          );
        }
      }

      // Verifikasi transisi dari pos 51 (ujung jalur bersama) ke pos 52..56 (lajur akhir) hingga finish 57
      for (final color in LudoColor.values) {
        final endTrackAbs = LudoLogic.getAbsoluteTrackPosition(color, 51)!;
        final (endR, endC) = LudoBoardData.sharedTrackCoordinates[endTrackAbs];
        final homeCol = LudoBoardData.homeColumns[color]!;
        expect(homeCol.length, 5);

        // Pos 51 di jalur bersama bersebelahan langsung dengan petak pertama lajur akhir (pos 52)
        final (h0R, h0C) = homeCol.first;
        expect((endR - h0R).abs() + (endC - h0C).abs(), 1);

        // Setiap petak lajur akhir bersebelahan menuju segitiga tengah
        for (var s = 0; s < 4; s++) {
          final (rA, cA) = homeCol[s];
          final (rB, cB) = homeCol[s + 1];
          expect((rA - rB).abs() + (cA - cB).abs(), 1);
        }

        // Token finish (57) berada di dalam area pusat 3x3 (6..9, 6..9)
        final finishToken = LudoToken(
          id: '${color.symbolPrefix}1',
          playerId: 'P1',
          color: color,
          index: 1,
          position: 57,
        );
        final (finR, finC) = LudoBoardData.tokenBoardPosition(finishToken);
        expect(finR, inInclusiveRange(6.0, 9.0));
        expect(finC, inInclusiveRange(6.0, 9.0));
      }
    });

    test('3D Dice geometry: 6 faces, opposite faces sum to 7, and target rotations land on exact face', () {
      // Sisi berhadapan berjumlah 7 dan vektor pusatnya saling berlawanan di ruang 3D
      expect(LudoDice3D.oppositeFacePairs.length, 3);
      for (final (faceA, faceB) in LudoDice3D.oppositeFacePairs) {
        expect(faceA + faceB, 7);
        final matA = LudoDice3D.localFaceMatrix(faceA, 15.0);
        final matB = LudoDice3D.localFaceMatrix(faceB, 15.0);
        expect(matA.entry(0, 3) + matB.entry(0, 3), closeTo(0.0, 1e-9));
        expect(matA.entry(1, 3) + matB.entry(1, 3), closeTo(0.0, 1e-9));
        expect(matA.entry(2, 3) + matB.entry(2, 3), closeTo(0.0, 1e-9));
      }

      // Untuk setiap nilai 1..6 dan berbagai kelipatan putaran penuh (X, Y, Z),
      // sisi paling depan selalu tepat sama dengan nilai dadu target.
      for (var face = 1; face <= 6; face++) {
        final (bx, by) = LudoDice3D.baseAnglesForFace(face);
        for (var turns = 0; turns <= 4; turns++) {
          final rx = bx + (2 * pi * turns);
          final ry = by + (2 * pi * (turns + 1));
          final rz = 2 * pi * turns;
          expect(LudoDice3D.frontFaceForAngles(rx, ry, rz), equals(face));
        }
      }
    });
  });
}

