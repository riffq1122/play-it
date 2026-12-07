import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/strings/ludo_strings.dart';
import '../../impostor/widgets/challenge_selector.dart';
import '../logic/ludo_logic.dart';
import '../models/ludo_models.dart';

class LudoController extends ChangeNotifier {
  LudoController({
    Random? random,
    List<int>? mockDiceRolls,
    this.diceRollDuration = const Duration(milliseconds: 950),
    this.diceResultHoldDuration = const Duration(milliseconds: 650),
    this.tokenStepDuration = const Duration(milliseconds: 170),
    this.yardExitDuration = const Duration(milliseconds: 220),
  })  : _random = random ?? Random(),
        _mockDiceQueue =
            mockDiceRolls != null ? List<int>.from(mockDiceRolls) : <int>[];

  final Random _random;
  final List<int> _mockDiceQueue;

  /// Durasi animasi putaran dadu 3D.
  final Duration diceRollDuration;

  /// Durasi jeda setelah dadu berhenti berputar untuk memperlihatkan angka hasil.
  final Duration diceResultHoldDuration;

  /// Durasi animasi per satu kotak saat bidak melangkah maju.
  final Duration tokenStepDuration;

  /// Durasi animasi saat bidak keluar dari kandang ke petak start.
  final Duration yardExitDuration;

  // Setup state (default 4 pemain sesuai spesifikasi)
  int _playerCount = LudoLogic.maxPlayers;
  TwoPlayerColorPair _twoPlayerColorPair = TwoPlayerColorPair.redYellow;
  final List<String> _draftNames = List<String>.generate(
    LudoLogic.maxPlayers,
    (index) => LudoStrings.defaultPlayerName(index + 1),
    growable: false,
  );
  final Set<int> _touchedNameIndexes = <int>{};
  bool _challengesEnabled = false;
  ChallengeType _challengeType = ChallengeType.tod;

  // Active game state
  LudoGameState _state = LudoLogic.createInitialState(
    playerNames: const ['Pemain 1', 'Pemain 2', 'Pemain 3', 'Pemain 4'],
  );

  Timer? _diceRollTimer;
  Timer? _diceHoldTimer;
  Timer? _tokenStepTimer;
  bool _isDiceAnimating = false;
  bool _isTokenAnimating = false;

  int get playerCount => _playerCount;
  TwoPlayerColorPair get twoPlayerColorPair => _twoPlayerColorPair;
  bool get challengesEnabled => _challengesEnabled;
  ChallengeType get challengeType => _challengeType;
  LudoGameState get state => _state;
  bool get isDiceAnimating => _isDiceAnimating;
  bool get isTokenAnimating => _isTokenAnimating;

  List<String> get activeDraftNames =>
      List<String>.unmodifiable(_draftNames.take(_playerCount));

  List<LudoColor> get assignedColors => LudoLogic.assignColorsForPlayerCount(
        _playerCount,
        twoPlayerPair: _twoPlayerColorPair,
      );

  Map<int, String> get nameErrors => LudoLogic.validateSetupNames(
        activeDraftNames,
        touchedIndexes: _touchedNameIndexes
            .where((idx) => idx < _playerCount)
            .toSet(),
      );

  bool get canStartGame => nameErrors.isEmpty;

  /// Mengantrekan nilai dadu mock untuk keperluan pengujian / reproduksi skenario.
  void enqueueMockDice(Iterable<int> values) {
    _mockDiceQueue.addAll(values);
  }

  void clearMockDice() {
    _mockDiceQueue.clear();
  }

  void setPlayerCount(int count) {
    final clamped = count.clamp(LudoLogic.minPlayers, LudoLogic.maxPlayers);
    if (clamped == _playerCount) return;
    _playerCount = clamped;
    notifyListeners();
  }

  void setTwoPlayerColorPair(TwoPlayerColorPair pair) {
    if (_twoPlayerColorPair == pair) return;
    _twoPlayerColorPair = pair;
    notifyListeners();
  }

  void setChallengesEnabled(bool value) {
    if (_challengesEnabled == value) return;
    _challengesEnabled = value;
    notifyListeners();
  }

  void setChallengeType(ChallengeType type) {
    if (_challengeType == type) return;
    _challengeType = type;
    notifyListeners();
  }

  void updatePlayerName(int index, String value) {
    if (index < 0 || index >= _draftNames.length) return;
    _draftNames[index] = value;
    _touchedNameIndexes.add(index);
    notifyListeners();
  }

  /// Memulai permainan dari konfigurasi Setup saat ini.
  /// Urutan giliran selalu mengikuti urutan warna tetap pada form.
  bool startGame() {
    if (!canStartGame) return false;
    _cancelTimers();

    final resolved = LudoLogic.resolveSetupNames(activeDraftNames);
    for (var i = 0; i < resolved.length; i++) {
      _draftNames[i] = resolved[i];
    }
    _touchedNameIndexes.clear();

    _state = LudoLogic.createInitialState(
      playerNames: resolved,
      playerColors: assignedColors,
      twoPlayerPair: _twoPlayerColorPair,
      challengesEnabled: _challengesEnabled,
      challengeType: _challengeType,
    );
    notifyListeners();
    return true;
  }

  /// Mengatur state permainan secara langsung (berguna untuk pengujian skenario).
  void setGameState(LudoGameState newState) {
    _cancelTimers();
    _state = newState;
    notifyListeners();
  }

  /// Daftar bidak yang valid untuk dipilih pada giliran saat ini.
  List<LudoToken> get currentValidMoves {
    if (_state.phase != LudoPhase.selectToken || _state.diceValue == null) {
      return const <LudoToken>[];
    }
    return LudoLogic.getValidMoves(_state, _state.diceValue!);
  }

  /// Melempar dadu pada giliran aktif:
  /// 1. Hasil ditentukan lebih dulu oleh `rollDice()`.
  /// 2. Jika tidak dalam mode `reduceMotion`, masuk ke fase `LudoPhase.animating`
  ///    selama `diceRollDuration` (berputar) + `diceResultHoldDuration` (jeda melihat hasil)
  ///    sambil mengunci seluruh input.
  /// 3. Setelah jeda selesai, menerapkan hasil (dan otomatis menggerakkan bidak jika hanya ada 1 opsi).
  int? rollDice({
    int? forcedDice,
    bool autoMoveImmediately = false,
    bool reduceMotion = false,
  }) {
    if (_state.phase != LudoPhase.roll ||
        _isDiceAnimating ||
        _isTokenAnimating) {
      return null;
    }

    final int dice;
    if (forcedDice != null) {
      dice = forcedDice;
    } else if (_mockDiceQueue.isNotEmpty) {
      dice = _mockDiceQueue.removeAt(0);
    } else {
      dice = LudoLogic.rollDice(_random);
    }

    final nextRollId = _state.rollId + 1;

    if (reduceMotion || diceRollDuration == Duration.zero) {
      _applySettledDiceRoll(
        dice,
        rollId: nextRollId,
        autoMoveImmediately: autoMoveImmediately,
        reduceMotion: reduceMotion,
      );
      return dice;
    }

    _isDiceAnimating = true;
    _state = _state.copyWith(
      phase: LudoPhase.animating,
      diceValue: dice,
      lastDiceValue: dice,
      rollId: nextRollId,
      clearLastStatusMessage: true,
    );
    notifyListeners();

    _diceRollTimer?.cancel();
    _diceRollTimer = Timer(diceRollDuration, () {
      _diceRollTimer = null;

      // Jeda singkat setelah dadu berhenti berputar agar angka hasil jelas terbaca
      if (diceResultHoldDuration == Duration.zero) {
        _isDiceAnimating = false;
        _applySettledDiceRoll(
          dice,
          rollId: nextRollId,
          autoMoveImmediately: autoMoveImmediately,
          reduceMotion: false,
        );
        return;
      }

      _diceHoldTimer?.cancel();
      _diceHoldTimer = Timer(diceResultHoldDuration, () {
        _isDiceAnimating = false;
        _diceHoldTimer = null;
        _applySettledDiceRoll(
          dice,
          rollId: nextRollId,
          autoMoveImmediately: autoMoveImmediately,
          reduceMotion: false,
        );
      });
    });

    return dice;
  }

  void _applySettledDiceRoll(
    int dice, {
    required int rollId,
    required bool autoMoveImmediately,
    required bool reduceMotion,
  }) {
    _state = LudoLogic.applyDiceRoll(
      _state.copyWith(rollId: rollId, lastDiceValue: dice),
      dice,
    );
    notifyListeners();

    // Jika hanya ada 1 bidak valid, gerakkan otomatis (dengan animasi langkah smooth)
    if (_state.phase == LudoPhase.selectToken) {
      final valid = LudoLogic.getValidMoves(_state, dice);
      if (valid.length == 1) {
        selectToken(
          valid.first.id,
          reduceMotion: reduceMotion || autoMoveImmediately,
        );
      }
    }
  }

  /// Memilih dan menggerakkan bidak [tokenId] dengan animasi halus kotak demi kotak
  /// dari posisi awal hingga petak tujuan, lalu menerapkan aturan akhir (`LudoLogic.applyMove`).
  bool selectToken(String tokenId, {bool reduceMotion = false}) {
    if (_state.phase != LudoPhase.selectToken ||
        _state.diceValue == null ||
        _isTokenAnimating) {
      return false;
    }
    final valid = currentValidMoves;
    final movingToken = valid.cast<LudoToken?>().firstWhere(
          (t) => t?.id == tokenId,
          orElse: () => null,
        );
    if (movingToken == null) {
      return false;
    }

    final dice = _state.diceValue!;
    final preMoveState = _state;

    // Jika reduceMotion aktif atau durasi animasi nol, langsung terapkan langkah
    final isInstant = reduceMotion ||
        (movingToken.isInYard
            ? yardExitDuration == Duration.zero
            : tokenStepDuration == Duration.zero);
    if (isInstant) {
      _cancelTimers();
      _state = LudoLogic.applyMove(preMoveState, tokenId, dice).copyWith(
        clearMovingTokenId: true,
      );
      notifyListeners();
      return true;
    }

    _isTokenAnimating = true;

    // Kasus 1: Bidak keluar dari kandang (posisi 0 -> 1)
    if (movingToken.isInYard) {
      _updateVisualTokenPosition(tokenId, 1);
      _tokenStepTimer?.cancel();
      _tokenStepTimer = Timer(yardExitDuration, () {
        _finishAnimatedMove(preMoveState, tokenId, dice);
      });
      return true;
    }

    // Kasus 2: Bidak maju kotak demi kotak (startPos + 1 .. startPos + dice)
    final startPos = movingToken.position;
    var currentStep = 1;

    void advanceStep() {
      _updateVisualTokenPosition(tokenId, startPos + currentStep);
      _tokenStepTimer?.cancel();
      _tokenStepTimer = Timer(tokenStepDuration, () {
        if (currentStep < dice) {
          currentStep += 1;
          advanceStep();
        } else {
          _finishAnimatedMove(preMoveState, tokenId, dice);
        }
      });
    }

    advanceStep();
    return true;
  }

  void _updateVisualTokenPosition(String tokenId, int visualPosition) {
    final updatedTokens = _state.tokens
        .map(
          (t) => t.id == tokenId ? t.copyWith(position: visualPosition) : t,
        )
        .toList(growable: false);
    _state = _state.copyWith(
      phase: LudoPhase.animating,
      tokens: List<LudoToken>.unmodifiable(updatedTokens),
      movingTokenId: tokenId,
    );
    notifyListeners();
  }

  void _finishAnimatedMove(
    LudoGameState preMoveState,
    String tokenId,
    int dice,
  ) {
    _isTokenAnimating = false;
    _tokenStepTimer = null;
    _state = LudoLogic.applyMove(preMoveState, tokenId, dice).copyWith(
      clearMovingTokenId: true,
    );
    notifyListeners();
  }

  /// Mengulangi permainan dari awal dengan daftar pemain dan warna yang sama.
  void restartSamePlayers() {
    _cancelTimers();
    final names = _state.players.map((p) => p.name).toList(growable: false);
    final colors = _state.players.map((p) => p.color).toList(growable: false);
    _state = LudoLogic.createInitialState(
      playerNames: names,
      playerColors: colors,
      twoPlayerPair: _twoPlayerColorPair,
      challengesEnabled: _state.challengesEnabled,
      challengeType: _state.challengeType,
    );
    notifyListeners();
  }

  /// Kembali ke halaman Setup dan membersihkan timer aktif.
  void resetToSetup() {
    _cancelTimers();
    _touchedNameIndexes.clear();
    notifyListeners();
  }

  void _cancelTimers() {
    _diceRollTimer?.cancel();
    _diceRollTimer = null;
    _diceHoldTimer?.cancel();
    _diceHoldTimer = null;
    _tokenStepTimer?.cancel();
    _tokenStepTimer = null;
    _isDiceAnimating = false;
    _isTokenAnimating = false;
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }
}
