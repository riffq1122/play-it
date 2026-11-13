import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

class HandSlapController extends ChangeNotifier {
  HandSlapController({Random? random, this.targetScore = 5})
    : _random = random ?? Random();

  final Random _random;
  final int targetScore;

  int _playerMode = 4;
  bool _isWaiting = true;
  bool _isGrabTime = false;
  int? _grabbingPlayer;
  int? _winnerIndex;

  final List<int> _scores = [0, 0, 0, 0];
  final List<bool> _frozenPlayers = [false, false, false, false];
  final Map<int, Timer?> _freezeTimers = {};

  Timer? _waitTimer;
  Timer? _roundResetTimer;
  bool _isDisposed = false;

  int get playerMode => _playerMode;
  bool get isWaiting => _isWaiting;
  bool get isGrabTime => _isGrabTime;
  int? get grabbingPlayer => _grabbingPlayer;
  int? get winnerIndex => _winnerIndex;
  bool get isGameOver => _winnerIndex != null;

  List<int> get scores => List.unmodifiable(_scores);

  int scoreOf(int playerIndex) => _scores[playerIndex];

  bool isPlayerFrozen(int playerIndex) => _frozenPlayers[playerIndex];

  /// Mengubah jumlah pemain (2 atau 4) dan mengulang permainan dari awal.
  void setPlayerMode(int mode) {
    if (mode != 2 && mode != 4) return;
    if (_playerMode == mode) return;
    _playerMode = mode;
    resetGame();
  }

  /// Memulai atau mengulang permainan dari skor 0.
  void resetGame() {
    _cancelAllTimers();
    for (var i = 0; i < _scores.length; i++) {
      _scores[i] = 0;
      _frozenPlayers[i] = false;
    }
    _grabbingPlayer = null;
    _winnerIndex = null;
    startWaitingPhase();
  }

  /// Masuk ke Fase Menunggu: jaring laba-laba menutupi ikan selama 2-5 detik acak.
  void startWaitingPhase() {
    _waitTimer?.cancel();
    _roundResetTimer?.cancel();

    _isWaiting = true;
    _isGrabTime = false;
    _grabbingPlayer = null;
    _safeNotify();

    // Timer acak antara 2000ms (2 detik) hingga 5000ms (5 detik).
    final delayMs = 2000 + _random.nextInt(3001);
    _waitTimer = Timer(Duration(milliseconds: delayMs), () {
      if (_isDisposed || isGameOver) return;
      _isWaiting = false;
      _isGrabTime = true;
      _safeNotify();
    });
  }

  /// Menangani aksi tap tombol dari pemain ke-[playerIndex].
  void onPlayerTap(int playerIndex) {
    if (playerIndex < 0 || playerIndex >= _playerMode) return;
    if (isGameOver) return;

    // Jika tombol pemain sedang terkunci/beku akibat curi start, abaikan tap.
    if (_frozenPlayers[playerIndex]) return;

    // Jika ronde sedang dalam animasi tangkapan pemain lain, abaikan tap.
    if (_grabbingPlayer != null) return;

    // KASUS 1: Curi Start (False Start) saat jaring masih menutupi ikan.
    if (_isWaiting) {
      _applyFalseStartPenalty(playerIndex);
      return;
    }

    // KASUS 2: Sukses menangkap ikan saat jaring sudah hilang.
    if (_isGrabTime) {
      _waitTimer?.cancel();
      _isGrabTime = false;
      _isWaiting = false;
      _grabbingPlayer = playerIndex;
      _scores[playerIndex] += 1;
      _safeNotify();

      _roundResetTimer?.cancel();
      _roundResetTimer = Timer(const Duration(milliseconds: 850), () {
        if (_isDisposed) return;
        if (_scores[playerIndex] >= targetScore) {
          _winnerIndex = playerIndex;
          _grabbingPlayer = null;
          _safeNotify();
        } else {
          startWaitingPhase();
        }
      });
    }
  }

  void _applyFalseStartPenalty(int playerIndex) {
    _frozenPlayers[playerIndex] = true;
    _freezeTimers[playerIndex]?.cancel();
    _safeNotify();

    _freezeTimers[playerIndex] = Timer(const Duration(seconds: 2), () {
      if (_isDisposed) return;
      _frozenPlayers[playerIndex] = false;
      _safeNotify();
    });
  }

  void stopTimers() {
    _cancelAllTimers();
  }

  void _cancelAllTimers() {
    _waitTimer?.cancel();
    _waitTimer = null;
    _roundResetTimer?.cancel();
    _roundResetTimer = null;
    for (final timer in _freezeTimers.values) {
      timer?.cancel();
    }
    _freezeTimers.clear();
  }

  void _safeNotify() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _cancelAllTimers();
    super.dispose();
  }
}

