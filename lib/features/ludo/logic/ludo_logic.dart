import 'dart:math';

import '../../../core/strings/ludo_strings.dart';
import '../../impostor/widgets/challenge_selector.dart';
import '../models/ludo_models.dart';

/// Kumpulan fungsi murni (pure functions) untuk logika, aturan, dan validasi Ludo.
abstract final class LudoLogic {
  static const int minPlayers = 2;
  static const int maxPlayers = 4;
  static const int tokensPerPlayer = 4;
  static const int trackLength = 52;
  static const int maxSharedTrackPosition = 51;
  static const int minHomeColumnPosition = 52;
  static const int maxHomeColumnPosition = 56;
  static const int finishPosition = 57;
  static const int maxNameLength = 12;

  /// 8 petak aman absolut di jalur bersama (4 petak start + 4 petak bintang).
  static const Set<int> safeSquares = {0, 8, 13, 21, 26, 34, 39, 47};

  /// 4 petak start absolut di jalur bersama.
  static const Set<int> startSquares = {0, 13, 26, 39};

  /// 4 petak bintang absolut di jalur bersama.
  static const Set<int> starSquares = {8, 21, 34, 47};

  /// Memeriksa apakah posisi absolut `0..51` di jalur bersama adalah petak aman.
  static bool isSafeSquare(int absolutePosition) =>
      safeSquares.contains(absolutePosition);

  /// Menghitung posisi absolut di jalur bersama:
  /// `(offset warna + posisi - 1) mod 52` untuk `1 <= relativePosition <= 51`.
  /// Mengembalikan `null` jika bidak berada di kandang (`0`), lajur akhir (`52..56`),
  /// atau finish (`57`).
  static int? getAbsoluteTrackPosition(
    LudoColor color,
    int relativePosition,
  ) {
    if (relativePosition < 1 || relativePosition > maxSharedTrackPosition) {
      return null;
    }
    return (color.trackOffset + relativePosition - 1) % trackLength;
  }

  /// Menentukan warna untuk setiap pemain berdasarkan jumlah pemain:
  /// - 4 pemain: Merah, Hijau, Kuning, Biru (searah jarum jam).
  /// - 3 pemain: Merah, Hijau, Kuning.
  /// - 2 pemain: Merah & Kuning (default) atau Hijau & Biru (duduk berseberangan).
  static List<LudoColor> assignColorsForPlayerCount(
    int playerCount, {
    TwoPlayerColorPair twoPlayerPair = TwoPlayerColorPair.redYellow,
  }) {
    switch (playerCount) {
      case 2:
        return List<LudoColor>.unmodifiable(twoPlayerPair.colors);
      case 3:
        return const [LudoColor.red, LudoColor.green, LudoColor.yellow];
      case 4:
      default:
        return const [
          LudoColor.red,
          LudoColor.green,
          LudoColor.yellow,
          LudoColor.blue,
        ];
    }
  }

  /// Memotong spasi tepi dan mengisi nama kosong dengan default `"Pemain 1"`, dst.
  static List<String> resolveSetupNames(List<String> rawNames) {
    return List<String>.generate(rawNames.length, (i) {
      final trimmed = rawNames[i].trim();
      return trimmed.isEmpty ? LudoStrings.defaultPlayerName(i + 1) : trimmed;
    }, growable: false);
  }

  /// Memvalidasi daftar nama pemain pada halaman Setup.
  ///
  /// Aturan:
  /// - Spasi di tepi dipotong (`trim()`).
  /// - Jika pengguna mengedit field hingga kosong (`touchedIndexes.contains(i)` dan
  ///   `trimmed.isEmpty`) atau mengisi hanya spasi (`raw.isNotEmpty && trimmed.isEmpty`),
  ///   menghasilkan error `nameRequiredError`.
  /// - Jika `requireNonEmpty == true`, semua string yang `trimmed.isEmpty` juga
  ///   menghasilkan `nameRequiredError`.
  /// - Panjang nama efektif wajib 1–12 karakter (`nameTooLongError` jika > 12).
  /// - Nama tidak boleh kembar (tidak peka huruf besar/kecil), termasuk terhadap
  ///   nama default `"Pemain X"` pada field yang masih kosong.
  static Map<int, String> validateSetupNames(
    List<String> rawNames, {
    Set<int> touchedIndexes = const <int>{},
    bool requireNonEmpty = false,
  }) {
    final errors = <int, String>{};
    final effectiveNames = <int, String>{};

    for (var i = 0; i < rawNames.length; i++) {
      final raw = rawNames[i];
      final trimmed = raw.trim();
      final isWhitespaceOnly = raw.isNotEmpty && trimmed.isEmpty;
      final isExplicitlyCleared = touchedIndexes.contains(i) && trimmed.isEmpty;

      if (isWhitespaceOnly ||
          isExplicitlyCleared ||
          (requireNonEmpty && trimmed.isEmpty)) {
        errors[i] = LudoStrings.nameRequiredError;
        continue;
      }

      if (trimmed.length > maxNameLength) {
        errors[i] = LudoStrings.nameTooLongError;
        continue;
      }

      final effective =
          trimmed.isEmpty ? LudoStrings.defaultPlayerName(i + 1) : trimmed;
      effectiveNames[i] = effective;
    }

    // Cek nama kembar (case-insensitive)
    final seenByLower = <String, List<int>>{};
    effectiveNames.forEach((index, name) {
      final key = name.toLowerCase();
      seenByLower.putIfAbsent(key, () => <int>[]).add(index);
    });

    for (final entry in seenByLower.entries) {
      if (entry.value.length > 1) {
        for (final idx in entry.value) {
          errors.putIfAbsent(idx, () => LudoStrings.duplicateNameError);
        }
      }
    }

    return errors;
  }

  /// Membuat state awal permainan Ludo.
  static LudoGameState createInitialState({
    required List<String> playerNames,
    List<LudoColor>? playerColors,
    TwoPlayerColorPair twoPlayerPair = TwoPlayerColorPair.redYellow,
    bool challengesEnabled = false,
    ChallengeType challengeType = ChallengeType.tod,
  }) {
    if (playerNames.length < minPlayers || playerNames.length > maxPlayers) {
      throw ArgumentError(
        'Jumlah pemain Ludo harus antara $minPlayers dan $maxPlayers.',
      );
    }

    final resolvedNames = resolveSetupNames(playerNames);
    final colors = playerColors ??
        assignColorsForPlayerCount(
          resolvedNames.length,
          twoPlayerPair: twoPlayerPair,
        );

    final players = <LudoPlayer>[];
    final tokens = <LudoToken>[];

    for (var i = 0; i < resolvedNames.length; i++) {
      final color = colors[i];
      final playerId = 'P${i + 1}';
      players.add(
        LudoPlayer(
          id: playerId,
          name: resolvedNames[i],
          color: color,
        ),
      );

      for (var t = 1; t <= tokensPerPlayer; t++) {
        tokens.add(
          LudoToken(
            id: '${color.symbolPrefix}$t',
            playerId: playerId,
            color: color,
            index: t,
            position: 0,
          ),
        );
      }
    }

    return LudoGameState(
      players: List<LudoPlayer>.unmodifiable(players),
      tokens: List<LudoToken>.unmodifiable(tokens),
      currentPlayerIndex: 0,
      diceValue: null,
      lastDiceValue: 1,
      consecutiveSixes: 0,
      phase: LudoPhase.roll,
      finishOrder: const <String>[],
      challengesEnabled: challengesEnabled,
      challengeType: challengeType,
    );
  }

  /// Melempar dadu 1..6 secara acak seragam.
  static int rollDice([Random? random]) {
    final rng = random ?? Random();
    return rng.nextInt(6) + 1;
  }

  /// Memeriksa apakah petak absolut `absoluteSquare` di jalur bersama memiliki
  /// blokade lawan (2 atau lebih bidak milik satu warna lawan yang sama).
  static bool hasOpponentBlockadeAt(
    List<LudoToken> tokens,
    LudoColor movingColor,
    int absoluteSquare,
  ) {
    // Petak aman (4 start + 4 bintang) tidak membentuk blokade agar bidak lawan
    // tetap dapat melewati atau mendarat di petak aman.
    if (isSafeSquare(absoluteSquare)) {
      return false;
    }
    final countsByOpponentColor = <LudoColor, int>{};
    for (final token in tokens) {
      if (token.color == movingColor) continue;
      if (token.absolutePosition == absoluteSquare) {
        final nextCount = (countsByOpponentColor[token.color] ?? 0) + 1;
        if (nextCount >= 2) {
          return true;
        }
        countsByOpponentColor[token.color] = nextCount;
      }
    }
    return false;
  }

  /// Mengembalikan daftar bidak milik pemain yang sedang mendapat giliran
  /// yang valid untuk digerakkan dengan angka `dice`.
  static List<LudoToken> getValidMoves(LudoGameState state, int dice) {
    if (dice < 1 || dice > 6) return const <LudoToken>[];
    if (state.phase == LudoPhase.gameOver) return const <LudoToken>[];

    final currentPlayer = state.currentPlayer;
    if (state.isPlayerFinished(currentPlayer.id)) {
      return const <LudoToken>[];
    }

    final playerTokens = state.tokensOfPlayer(currentPlayer.id);
    final validTokens = <LudoToken>[];

    for (final token in playerTokens) {
      if (_isTokenMoveValid(state.tokens, token, dice)) {
        validTokens.add(token);
      }
    }

    return List<LudoToken>.unmodifiable(validTokens);
  }

  static bool _isTokenMoveValid(
    List<LudoToken> allTokens,
    LudoToken token,
    int dice,
  ) {
    // Bidak yang sudah finish (57) tidak bisa digerakkan lagi
    if (token.isFinished) return false;

    // Bidak di kandang (0) hanya bisa keluar ke posisi 1 jika dadu = 6
    if (token.isInYard) {
      if (dice != 6) return false;
      final startAbs = getAbsoluteTrackPosition(token.color, 1)!;
      // Tidak boleh mendarat di petak start jika sedang diblokade lawan (>= 2 bidak lawan sewarna)
      if (hasOpponentBlockadeAt(allTokens, token.color, startAbs)) {
        return false;
      }
      return true;
    }

    final targetPosition = token.position + dice;

    // Harus mencapai posisi 57 dengan angka dadu tepat
    if (targetPosition > finishPosition) {
      return false;
    }

    // Periksa setiap petak yang dilewati maupun petak pendaratan (token.position + 1 .. targetPosition)
    // Lawan tidak boleh melewati atau mendarat di blokade lawan (>= 2 bidak lawan sewarna).
    for (var stepPos = token.position + 1; stepPos <= targetPosition; stepPos++) {
      if (stepPos <= maxSharedTrackPosition) {
        final stepAbs = getAbsoluteTrackPosition(token.color, stepPos)!;
        if (hasOpponentBlockadeAt(allTokens, token.color, stepAbs)) {
          return false;
        }
      }
    }

    return true;
  }

  /// Menerapkan hasil lemparan dadu ke `state`:
  /// - Menangani aturan tiga angka 6 berturut-turut (lemparan ke-3 dibatalkan & giliran berpindah).
  /// - Jika tidak ada langkah valid, mencatat `"Tidak ada langkah"` dan memindahkan giliran.
  /// - Jika ada langkah valid, mengubah `phase` menjadi `LudoPhase.selectToken`.
  static LudoGameState applyDiceRoll(LudoGameState state, int dice) {
    if (dice < 1 || dice > 6) {
      throw ArgumentError.value(dice, 'dice', 'Nilai dadu harus 1..6');
    }
    if (state.phase == LudoPhase.gameOver) return state;

    final updatedSixes = dice == 6 ? state.consecutiveSixes + 1 : 0;

    // Aturan tiga 6 berturut-turut: lemparan ke-3 dibatalkan, bidak tidak bergerak,
    // giliran langsung berpindah ke pemain berikutnya.
    if (updatedSixes >= 3) {
      final cancelledState = state.copyWith(
        diceValue: dice,
        lastDiceValue: dice,
        consecutiveSixes: 0,
        lastStatusMessage: LudoStrings.threeSixesMessage,
        diceRolledInCurrentStep: false,
      );
      return nextTurn(cancelledState);
    }

    final rolledState = state.copyWith(
      diceValue: dice,
      lastDiceValue: dice,
      consecutiveSixes: updatedSixes,
      phase: LudoPhase.selectToken,
      clearLastStatusMessage: true,
      diceRolledInCurrentStep: true,
    );

    final validMoves = getValidMoves(rolledState, dice);
    if (validMoves.isEmpty) {
      final noMoveState = rolledState.copyWith(
        lastStatusMessage: LudoStrings.noValidMovesMessage,
        diceRolledInCurrentStep: false,
      );
      return nextTurn(noMoveState);
    }

    return rolledState;
  }

  /// Mengeksekusi langkah bidak `tokenId` sejauh `dice` pada `state`.
  ///
  /// Menangani:
  /// - Keluar kandang ke posisi 1 saat `dice == 6`.
  /// - Maju di jalur bersama / lajur akhir / finish.
  /// - Menangkap (capture) bidak lawan di petak jalur bersama yang bukan petak aman.
  /// - Aturan tiga 6 berturut-turut (bila dipanggil langsung tanpa `applyDiceRoll`).
  /// - Bonus lemparan jika (a) `dice == 6`, (b) menangkap bidak lawan, atau (c) bidak mencapai finish.
  /// - Pemeriksaan kemenangan (`checkWin`) dan perpindahan giliran (`nextTurn`).
  static LudoGameState applyMove(
    LudoGameState state,
    String tokenId,
    int dice,
  ) {
    if (dice < 1 || dice > 6) {
      throw ArgumentError.value(dice, 'dice', 'Nilai dadu harus 1..6');
    }
    if (state.phase == LudoPhase.gameOver) return state;

    final player = state.currentPlayer;

    // Jika applyMove dipanggil langsung tanpa applyDiceRoll, hitung consecutiveSixes di sini.
    final int effectiveSixes;
    if (state.diceRolledInCurrentStep) {
      effectiveSixes = state.consecutiveSixes;
    } else {
      effectiveSixes = dice == 6 ? state.consecutiveSixes + 1 : 0;
    }

    if (effectiveSixes >= 3) {
      final cancelledState = state.copyWith(
        diceValue: dice,
        lastDiceValue: dice,
        consecutiveSixes: 0,
        lastStatusMessage: LudoStrings.threeSixesMessage,
        diceRolledInCurrentStep: false,
      );
      return nextTurn(cancelledState);
    }

    final validMoves = getValidMoves(state, dice);
    final movingToken = validMoves.cast<LudoToken?>().firstWhere(
          (t) => t?.id == tokenId,
          orElse: () => null,
        );

    if (movingToken == null) {
      throw ArgumentError(
        'Bidak $tokenId bukan langkah yang valid untuk dadu $dice.',
      );
    }

    final bool leavingYard = movingToken.isInYard;
    final int newPosition = leavingYard ? 1 : movingToken.position + dice;
    final int? landingAbs = getAbsoluteTrackPosition(
      movingToken.color,
      newPosition,
    );

    // Periksa apakah menangkap bidak lawan di petak jalur bersama yang bukan petak aman
    var didCapture = false;
    final canCaptureHere = landingAbs != null && !isSafeSquare(landingAbs);

    final updatedTokens = state.tokens.map((t) {
      if (t.id == movingToken.id) {
        return t.copyWith(position: newPosition);
      }
      if (canCaptureHere &&
          t.color != movingToken.color &&
          t.absolutePosition == landingAbs) {
        didCapture = true;
        return t.copyWith(position: 0);
      }
      return t;
    }).toList(growable: false);

    final didFinish = newPosition == finishPosition;

    final movedState = state.copyWith(
      tokens: List<LudoToken>.unmodifiable(updatedTokens),
      diceValue: dice,
      lastDiceValue: dice,
      consecutiveSixes: effectiveSixes,
      lastStatusMessage: (dice == 6 || didCapture || didFinish)
          ? LudoStrings.bonusRollMessage
          : null,
      clearLastStatusMessage: !(dice == 6 || didCapture || didFinish),
      diceRolledInCurrentStep: false,
    );

    // Periksa status kemenangan & peringkat finishOrder
    final winCheckedState = checkWin(movedState);
    if (winCheckedState.phase == LudoPhase.gameOver) {
      return winCheckedState;
    }

    // Jika pemain ini baru saja menyelesaikan ke-4 bidaknya, gilirannya selesai
    if (winCheckedState.isPlayerFinished(player.id)) {
      return nextTurn(winCheckedState);
    }

    // Bonus giliran jika: (a) dadu = 6, (b) menangkap bidak lawan, atau (c) bidak sampai finish
    final hasBonusTurn = dice == 6 || didCapture || didFinish;
    if (hasBonusTurn) {
      return winCheckedState.copyWith(
        phase: LudoPhase.roll,
        clearDiceValue: true,
        diceRolledInCurrentStep: false,
      );
    }

    return nextTurn(winCheckedState);
  }

  /// Memindahkan giliran ke pemain berikutnya yang belum selesai,
  /// serta me-reset `consecutiveSixes` dan `diceValue`.
  static LudoGameState nextTurn(LudoGameState state) {
    if (state.phase == LudoPhase.gameOver) return state;

    final totalPlayers = state.players.length;
    var nextIndex = state.currentPlayerIndex;

    for (var offset = 1; offset <= totalPlayers; offset++) {
      final candidateIndex = (state.currentPlayerIndex + offset) % totalPlayers;
      final candidatePlayer = state.players[candidateIndex];
      if (!state.isPlayerFinished(candidatePlayer.id)) {
        nextIndex = candidateIndex;
        break;
      }
    }

    return state.copyWith(
      currentPlayerIndex: nextIndex,
      clearDiceValue: true,
      consecutiveSixes: 0,
      phase: LudoPhase.roll,
      diceRolledInCurrentStep: false,
    );
  }

  /// Memeriksa apakah ada pemain yang sudah memasukkan keempat bidaknya ke finish (57),
  /// memperbarui `finishOrder`, dan menentukan apakah permainan selesai (`LudoPhase.gameOver`).
  static LudoGameState checkWin(LudoGameState state) {
    final updatedFinishOrder = List<String>.from(state.finishOrder);

    for (final player in state.players) {
      if (!updatedFinishOrder.contains(player.id)) {
        final finishedCount = state.finishCount(player.id);
        if (finishedCount == tokensPerPlayer) {
          updatedFinishOrder.add(player.id);
        }
      }
    }

    // Permainan selalu berlanjut sampai tersisa 1 pemain yang belum selesai;
    // pemain terakhir tersebut otomatis masuk urutan paling akhir (kalah).
    final unfinishedPlayers = state.players
        .where((p) => !updatedFinishOrder.contains(p.id))
        .toList(growable: false);

    if (unfinishedPlayers.length <= 1) {
      for (final remaining in unfinishedPlayers) {
        if (!updatedFinishOrder.contains(remaining.id)) {
          updatedFinishOrder.add(remaining.id);
        }
      }
      return state.copyWith(
        finishOrder: List<String>.unmodifiable(updatedFinishOrder),
        phase: LudoPhase.gameOver,
        clearDiceValue: true,
        diceRolledInCurrentStep: false,
      );
    }

    return state.copyWith(
      finishOrder: List<String>.unmodifiable(updatedFinishOrder),
    );
  }
}

