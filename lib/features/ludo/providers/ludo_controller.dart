import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/services/app_audio_service.dart';
import '../../../core/strings/ludo_strings.dart';
import '../../impostor/widgets/challenge_selector.dart';
import '../logic/ludo_logic.dart';
import '../models/ludo_models.dart';

class LudoController extends ChangeNotifier {
  LudoController({
    Random? random,
    List<int>? mockDiceRolls,
    AppAudioService? audioService,
    this.diceRollDuration = const Duration(milliseconds: 950),
    this.diceResultHoldDuration = const Duration(milliseconds: 650),
    this.tokenStepDuration = const Duration(milliseconds: 170),
    this.yardExitDuration = const Duration(milliseconds: 220),
    this.captureReturnStepDuration = const Duration(milliseconds: 45),
    this.captureReturnYardDuration = const Duration(milliseconds: 180),
  })  : _random = random ?? Random(),
        _mockDiceQueue =
            mockDiceRolls != null ? List<int>.from(mockDiceRolls) : <int>[],
        _audioService = audioService ?? AppAudioService.instance;

  final Random _random;
  final List<int> _mockDiceQueue;
  final AppAudioService _audioService;

  /// Durasi animasi putaran dadu 3D.
  final Duration diceRollDuration;

  /// Durasi jeda setelah dadu berhenti berputar untuk memperlihatkan angka hasil.
  final Duration diceResultHoldDuration;

  /// Durasi animasi per satu kotak saat bidak melangkah maju.
  final Duration tokenStepDuration;

  /// Durasi animasi saat bidak keluar dari kandang ke petak start.
  final Duration yardExitDuration;

  /// Durasi animasi per satu kotak saat bidak lawan yang termakan mundur ke markas.
  final Duration captureReturnStepDuration;

  /// Durasi animasi langkah terakhir bidak lawan yang termakan masuk ke kandang.
  final Duration captureReturnYardDuration;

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
    playerNames: List<String>.generate(
      LudoLogic.maxPlayers,
      (index) => LudoStrings.defaultPlayerName(index + 1),
      growable: false,
    ),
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

  List<String> get activeDraftNames => List<String>.unmodifiable(
        List<String>.generate(_playerCount, (i) {
          if (!_touchedNameIndexes.contains(i) &&
              LudoStrings.isDefaultPlayerName(_draftNames[i], i + 1)) {
            return LudoStrings.defaultPlayerName(i + 1);
          }
          return _draftNames[i];
        }, growable: false),
      );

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
    _audioService.playSfx(SfxType.gameStart);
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

    _audioService.playSfx(SfxType.whoosh);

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
      _audioService.playSfx(SfxType.tick);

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
      final nextState = LudoLogic.applyMove(preMoveState, tokenId, dice).copyWith(
        clearMovingTokenId: true,
      );
      _state = nextState;
      _audioService.playSfx(SfxType.move);
      _checkAndPlayPostMoveSfx(preMoveState, nextState, tokenId);
      notifyListeners();
      return true;
    }

    _isTokenAnimating = true;

    // Kasus 1: Bidak keluar dari kandang (posisi 0 -> 1)
    if (movingToken.isInYard) {
      _updateVisualTokenPosition(tokenId, 1);
      _tokenStepTimer?.cancel();
      _tokenStepTimer = Timer(yardExitDuration, () {
        _afterForwardAnimation(preMoveState, tokenId, dice);
      });
      return true;
    }

    // Kasus 2: Bidak maju kotak demi kotak (startPos + 1 .. startPos + dice)
    // Menggunakan Timer.periodic agar jeda antar langkah stabil tanpa drift kumulatif.
    final startPos = movingToken.position;
    var currentStep = 1;
    _updateVisualTokenPosition(tokenId, startPos + currentStep);
    _tokenStepTimer?.cancel();
    _tokenStepTimer = Timer.periodic(tokenStepDuration, (timer) {
      if (currentStep < dice) {
        currentStep += 1;
        _updateVisualTokenPosition(tokenId, startPos + currentStep);
      } else {
        timer.cancel();
        _tokenStepTimer = null;
        _afterForwardAnimation(preMoveState, tokenId, dice);
      }
    });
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
    _audioService.playSfx(SfxType.move);
    notifyListeners();
  }

  void _afterForwardAnimation(
    LudoGameState preMoveState,
    String tokenId,
    int dice,
  ) {
    final movingToken = preMoveState.tokens.firstWhere((t) => t.id == tokenId);
    final newPosition = movingToken.isInYard ? 1 : movingToken.position + dice;
    final landingAbs = LudoLogic.getAbsoluteTrackPosition(
      movingToken.color,
      newPosition,
    );
    final canCaptureHere =
        landingAbs != null && !LudoLogic.isSafeSquare(landingAbs);
    final capturedTokens = canCaptureHere
        ? preMoveState.tokens
            .where(
              (t) =>
                  t.color != movingToken.color &&
                  t.absolutePosition == landingAbs,
            )
            .toList(growable: false)
        : const <LudoToken>[];

    if (capturedTokens.isEmpty || captureReturnStepDuration == Duration.zero) {
      _finishAnimatedMove(preMoveState, tokenId, dice);
      return;
    }

    // Putar SFX ular berdesis tepat saat bidak lawan termakan dan mulai mundur
    _audioService.playSfx(SfxType.capture);
    _animateCapturedReturn(
      preMoveState: preMoveState,
      attackerTokenId: tokenId,
      dice: dice,
      capturedTokens: capturedTokens,
    );
  }

  void _animateCapturedReturn({
    required LudoGameState preMoveState,
    required String attackerTokenId,
    required int dice,
    required List<LudoToken> capturedTokens,
  }) {
    final retreatingPositions = <String, int>{
      for (final token in capturedTokens) token.id: token.position,
    };
    final primaryRetreatingId = capturedTokens.first.id;

    bool applyOneBackwardStep() {
      var anyStillOnTrack = false;
      for (final entry in retreatingPositions.entries.toList()) {
        if (entry.value > 0) {
          final nextPos = entry.value - 1;
          retreatingPositions[entry.key] = nextPos;
          if (nextPos > 0) {
            anyStillOnTrack = true;
          }
        }
      }

      final updatedTokens = _state.tokens.map((t) {
        final nextPos = retreatingPositions[t.id];
        if (nextPos != null) {
          return t.copyWith(position: nextPos);
        }
        return t;
      }).toList(growable: false);

      _state = _state.copyWith(
        phase: LudoPhase.animating,
        tokens: List<LudoToken>.unmodifiable(updatedTokens),
        movingTokenId: primaryRetreatingId,
      );
      notifyListeners();
      return anyStillOnTrack;
    }

    void scheduleYardFinish() {
      final finishDelay = captureReturnYardDuration > Duration.zero
          ? captureReturnYardDuration
          : captureReturnStepDuration;
      _tokenStepTimer?.cancel();
      _tokenStepTimer = Timer(finishDelay, () {
        _finishAnimatedMove(
          preMoveState,
          attackerTokenId,
          dice,
          captureSfxAlreadyPlayed: true,
        );
      });
    }

    final stillOnTrack = applyOneBackwardStep();
    if (!stillOnTrack) {
      scheduleYardFinish();
      return;
    }

    _tokenStepTimer?.cancel();
    _tokenStepTimer = Timer.periodic(captureReturnStepDuration, (timer) {
      final moreOnTrack = applyOneBackwardStep();
      if (!moreOnTrack) {
        timer.cancel();
        _tokenStepTimer = null;
        scheduleYardFinish();
      }
    });
  }

  void _finishAnimatedMove(
    LudoGameState preMoveState,
    String tokenId,
    int dice, {
    bool captureSfxAlreadyPlayed = false,
  }) {
    _isTokenAnimating = false;
    _tokenStepTimer = null;
    final nextState = LudoLogic.applyMove(preMoveState, tokenId, dice).copyWith(
      clearMovingTokenId: true,
    );
    _state = nextState;
    _checkAndPlayPostMoveSfx(
      preMoveState,
      nextState,
      tokenId,
      captureSfxAlreadyPlayed: captureSfxAlreadyPlayed,
    );
    notifyListeners();
  }

  void _checkAndPlayPostMoveSfx(
    LudoGameState prev,
    LudoGameState next,
    String movedTokenId, {
    bool captureSfxAlreadyPlayed = false,
  }) {
    if (next.finishOrder.length > prev.finishOrder.length ||
        next.phase == LudoPhase.gameOver) {
      _audioService.playSfx(SfxType.victory);
      return;
    }

    final nextById = <String, LudoToken>{
      for (final token in next.tokens) token.id: token,
    };
    final capturedOpponent = prev.tokens.any((prevToken) {
      if (prevToken.playerId == prev.currentPlayer.id ||
          prevToken.position <= 0) {
        return false;
      }
      final nextToken = nextById[prevToken.id];
      return nextToken != null && nextToken.position == 0;
    });
    if (capturedOpponent) {
      if (!captureSfxAlreadyPlayed) {
        _audioService.playSfx(SfxType.capture);
      }
      return;
    }

    final movedNext = nextById[movedTokenId];
    final landingAbs = movedNext?.absolutePosition;
    if (landingAbs != null && LudoLogic.isSafeSquare(landingAbs)) {
      _audioService.playSfx(SfxType.star);
    }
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
    _audioService.playSfx(SfxType.gameStart);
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
