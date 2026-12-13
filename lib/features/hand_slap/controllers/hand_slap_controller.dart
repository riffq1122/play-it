import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/services/app_audio_service.dart';
import '../hand_slap_punishment.dart';

/// Status animasi cakar masing-masing pemain.
enum PawState {
  /// Posisi awal (siap menekan tombol).
  idle,

  /// Cakar sedang memanjang menuju tepi luar jaring karena menekan saat jaring masih ada.
  extendingToWeb,

  /// Cakar mentok di tepi luar jaring dan bergetar cepat kiri-kanan.
  shakingAtWeb,

  /// Cakar ditarik balik lebih lambat setelah mentok di jaring (penalti).
  retractingSlowly,

  /// Cakar memanjang penuh sampai ke ikan di tengah.
  grabbingFish,

  /// Cakar ditarik kembali secara perlahan ke sisi pemenang sambil membawa ikan.
  retractingWithFish,

  /// Cakar pemain yang kalah cepat tetap memanjang ke tengah (luput, ikan sudah diambil).
  missingFish,
}

/// Fase posisi ikan di layar.
enum FishPhase {
  /// Ikan berada di tengah (atau sedang muncul halus dari bawah ke tengah).
  center,

  /// Ikan baru saja tertangkap oleh cakar di tengah.
  grabbedAtCenter,

  /// Ikan menempel pada cakar pemenang dan ikut ditarik perlahan ke sisi pemenang.
  carriedToWinner,

  /// Ikan sudah sampai di sisi pemenang; selama jeda 2 detik ikan belum muncul di tengah.
  hiddenDuringPause,

  /// Ikan di-reset ke bawah lingkaran tengah sebelum muncul halus ke tengah.
  spawningFromBottom,
}

class HandSlapController extends ChangeNotifier {
  HandSlapController({Random? random, int? targetScore})
    : _random = random ?? Random(),
      _targetScore = targetScore ?? 5;

  // Konstanta durasi False Start (mentok di jaring -> getar -> tarik balik lambat)
  static const Duration extendToWebDuration = Duration(milliseconds: 130);
  static const Duration shakeAtWebDuration = Duration(milliseconds: 350);
  static const Duration slowRetractDuration = Duration(milliseconds: 700);
  static const Duration normalRetractDuration = Duration(milliseconds: 260);

  // Konstanta durasi Tangkap Ikan -> Bawa Ikan ke Pemenang (lambat) -> Jeda Ronde -> Muncul Lagi
  static const Duration grabExtendDuration = Duration(milliseconds: 160);
  static const Duration carryFishRetractDuration = Duration(milliseconds: 1350);
  static const Duration roundEndingPauseDuration = Duration(milliseconds: 2000);
  static const Duration fishSpawnResetDuration = Duration(milliseconds: 50);
  static const Duration fishEmergeDuration = Duration(milliseconds: 320);

  final Random _random;
  int _targetScore = 5;

  int _playerMode = 4;
  bool _isPunishmentActive = false;
  PunishmentType _punishmentType = PunishmentType.tod;
  bool _isWaiting = true;
  bool _isGrabTime = false;
  bool _isRoundEnding = false;
  int? _grabbingPlayer;
  int? _winnerIndex;
  FishPhase _fishPhase = FishPhase.center;
  int _starBurstId = 0;

  final List<int> _scores = [0, 0, 0, 0];

  /// Status penalti disimpan PER PEMAIN agar penalti satu pemain tidak pernah mengunci pemain lain.
  final List<bool> _penalizedPlayers = [false, false, false, false];
  final List<PawState> _pawStates = [
    PawState.idle,
    PawState.idle,
    PawState.idle,
    PawState.idle,
  ];
  final Map<int, List<Timer>> _falseStartTimers = {};
  final List<Timer> _roundTimers = [];

  Timer? _waitTimer;
  bool _isDisposed = false;

  int get playerMode => _playerMode;
  int get targetScore => _targetScore;
  bool get isPunishmentActive => _isPunishmentActive;
  PunishmentType get punishmentType => _punishmentType;
  bool get isWaiting => _isWaiting;
  bool get isGrabTime => _isGrabTime;
  bool get isRoundEnding => _isRoundEnding;
  int? get grabbingPlayer => _grabbingPlayer;
  int? get winnerIndex => _winnerIndex;
  bool get isGameOver => _winnerIndex != null;
  FishPhase get fishPhase => _fishPhase;
  int get starBurstId => _starBurstId;

  List<int> get scores => List.unmodifiable(_scores);

  /// Daftar index pemain (0 .. playerMode - 1) dengan skor terendah.
  /// Jika skor terendah seri, semua pemain yang seri di posisi terendah masuk ke daftar ini.
  List<int> get lowestScoringPlayers {
    var minScore = _scores[0];
    for (var i = 1; i < _playerMode; i++) {
      if (_scores[i] < minScore) {
        minScore = _scores[i];
      }
    }
    final lowest = <int>[];
    for (var i = 0; i < _playerMode; i++) {
      if (_scores[i] == minScore) {
        lowest.add(i);
      }
    }
    return lowest;
  }

  int scoreOf(int playerIndex) => _scores[playerIndex];

  PawState pawStateOf(int playerIndex) => _pawStates[playerIndex];

  /// Mengembalikan true bila pemain ke-[playerIndex] sedang menjalani penalti false start
  /// (cakar memanjang ke jaring, bergetar di tepi jaring, atau ditarik balik lambat).
  bool isPlayerPenalized(int playerIndex) => _penalizedPlayers[playerIndex];

  /// Alias kompatibilitas untuk mengecek apakah tombol pemain tersebut sedang terkunci penalti.
  bool isPlayerFrozen(int playerIndex) => _penalizedPlayers[playerIndex];

  /// Mengubah jumlah pemain (2, 3, atau 4) dan mengulang permainan dari awal.
  void setPlayerMode(int mode) {
    if (mode != 2 && mode != 3 && mode != 4) return;
    if (_playerMode == mode) return;
    _playerMode = mode;
    resetGame();
  }

  /// Mengatur target skor kemenangan (5, 7, atau 10, default 5) dan mengulang permainan dari awal.
  void setTargetScore(int target) {
    if (target != 5 && target != 7 && target != 10) return;
    if (_targetScore == target) return;
    _targetScore = target;
    resetGame();
  }

  /// Mengatur status aktif/tidaknya tantangan hukuman yang dipilih di halaman Setup.
  void setPunishmentActive(bool active) {
    if (_isPunishmentActive == active) return;
    _isPunishmentActive = active;
    _safeNotify();
  }

  /// Menyimpan jenis hukuman yang dipilih di halaman Setup.
  void setPunishmentType(PunishmentType type) {
    if (_punishmentType == type) return;
    _punishmentType = type;
    _safeNotify();
  }

  /// Memulai atau mengulang permainan dari skor 0.
  void resetGame() {
    _cancelAllTimers();
    for (var i = 0; i < _scores.length; i++) {
      _scores[i] = 0;
      _penalizedPlayers[i] = false;
      _pawStates[i] = PawState.idle;
    }
    _grabbingPlayer = null;
    _winnerIndex = null;
    _isRoundEnding = false;
    _fishPhase = FishPhase.center;
    AppAudioService.instance.playSfx(SfxType.gameStart);
    startWaitingPhase();
  }

  /// Mereset seluruh state permainan dan menghentikan semua timer saat kembali ke Setup/Beranda.
  void resetToSetup() {
    _cancelAllTimers();
    for (var i = 0; i < _scores.length; i++) {
      _scores[i] = 0;
      _penalizedPlayers[i] = false;
      _pawStates[i] = PawState.idle;
    }
    _isPunishmentActive = false;
    _punishmentType = PunishmentType.tod;
    _isWaiting = true;
    _isGrabTime = false;
    _isRoundEnding = false;
    _grabbingPlayer = null;
    _winnerIndex = null;
    _fishPhase = FishPhase.center;
    _safeNotify();
  }

  /// Masuk ke Fase Bersiap (Menunggu): ikan di tengah ditutupi jaring selama 2-5 detik acak.
  void startWaitingPhase() {
    _waitTimer?.cancel();
    _clearRoundTimers();
    _clearAllFalseStartTimers();

    for (var i = 0; i < _pawStates.length; i++) {
      _penalizedPlayers[i] = false;
      _pawStates[i] = PawState.idle;
    }

    _isWaiting = true;
    _isGrabTime = false;
    _isRoundEnding = false;
    _grabbingPlayer = null;
    _fishPhase = FishPhase.center;
    _safeNotify();

    // Timer acak antara 2000ms (2 detik) hingga 5000ms (5 detik).
    final delayMs = 2000 + _random.nextInt(3001);
    _waitTimer = Timer(Duration(milliseconds: delayMs), () {
      if (_isDisposed || isGameOver) return;
      _isWaiting = false;
      _isGrabTime = true;
      _isRoundEnding = false;
      _grabbingPlayer = null;
      AppAudioService.instance.playSfx(SfxType.alert);
      _safeNotify();
    });
  }

  /// Menangani aksi tap tombol dari pemain ke-[playerIndex].
  void onPlayerTap(int playerIndex) {
    if (playerIndex < 0 || playerIndex >= _playerMode) return;
    if (isGameOver) return;

    // Abaikan tap selama fase jeda akhir ronde.
    if (_isRoundEnding) return;

    // Jika cakar pemain ini sendiri masih bergetar/ditarik balik karena false start,
    // hanya pemain ini yang terkunci (pemain lain tetap bebas menekan).
    if (_penalizedPlayers[playerIndex] ||
        _pawStates[playerIndex] != PawState.idle) {
      return;
    }

    // Sudah ada pemenang ronde: pemain lain tetap bisa menekan, cakarnya memanjang
    // ke tengah tetapi luput (tanpa poin), lalu ditarik balik normal.
    if (_grabbingPlayer != null) {
      _startMissSequence(playerIndex);
      return;
    }

    // KASUS 1: False Start saat jaring masih menutupi ikan (isWaiting == true).
    // Cakar mentok di tepi luar jaring, bergetar, lalu ditarik balik lambat.
    // Timer acak fase bersiap TIDAK di-reset.
    if (_isWaiting) {
      _startFalseStartSequence(playerIndex);
      return;
    }

    // KASUS 2: Jaring sudah terbuka (isGrabTime == true) -> Pemain tercepat menang ronde!
    if (_isGrabTime) {
      _waitTimer?.cancel();
      _isGrabTime = false;
      _isWaiting = false;
      _isRoundEnding = false;
      _grabbingPlayer = playerIndex;
      _scores[playerIndex] += 1;
      _pawStates[playerIndex] = PawState.grabbingFish;
      _fishPhase = FishPhase.grabbedAtCenter;
      _starBurstId += 1;
      AppAudioService.instance.playSfx(SfxType.grab);
      _safeNotify();

      _clearRoundTimers();

      // Tahap 1: Setelah cakar sampai di ikan, tarik cakar bersama ikan secara perlahan
      // (carryFishRetractDuration = 1350ms) menuju posisi pemenang.
      final retractTimer = Timer(grabExtendDuration, () {
        if (_isDisposed || _grabbingPlayer != playerIndex) return;
        _pawStates[playerIndex] = PawState.retractingWithFish;
        _fishPhase = FishPhase.carriedToWinner;
        _safeNotify();
      });

      // Tahap 2: Setelah ikan sampai di sisi pemenang, masuk ke fase jeda (isRoundEnding)
      // selama roundEndingPauseDuration (2000ms). Selama jeda: ikan & jaring belum muncul di tengah.
      final arriveAtWinnerTimer = Timer(
        grabExtendDuration + carryFishRetractDuration,
        () {
          if (_isDisposed) return;
          _pawStates[playerIndex] = PawState.idle;
          _fishPhase = FishPhase.hiddenDuringPause;
          _isRoundEnding = true;
          _safeNotify();

          // Tahap 3: Setelah jeda 2 detik selesai, cek apakah pemenang ronde sudah mencapai
          // targetScore. Jika ya, tampilkan layar hasil akhir; jika belum, mulai ronde baru.
          final pauseEndTimer = Timer(roundEndingPauseDuration, () {
            if (_isDisposed) return;
            if (_scores[playerIndex] >= targetScore) {
              _winnerIndex = playerIndex;
              _grabbingPlayer = null;
              _isRoundEnding = false;
              AppAudioService.instance.playSfx(SfxType.victory);
              _safeNotify();
              return;
            }

            _fishPhase = FishPhase.spawningFromBottom;
            _safeNotify();

            final nextRoundTimer = Timer(fishSpawnResetDuration, () {
              if (_isDisposed) return;
              startWaitingPhase();
            });
            _roundTimers.add(nextRoundTimer);
          });
          _roundTimers.add(pauseEndTimer);
        },
      );

      _roundTimers.addAll([retractTimer, arriveAtWinnerTimer]);
    }
  }

  void _startMissSequence(int playerIndex) {
    _cancelFalseStartTimersFor(playerIndex);
    _pawStates[playerIndex] = PawState.missingFish;
    AppAudioService.instance.playSfx(SfxType.whoosh);
    _safeNotify();

    final backTimer = Timer(grabExtendDuration, () {
      if (_isDisposed || _pawStates[playerIndex] != PawState.missingFish) return;
      _pawStates[playerIndex] = PawState.idle;
      _safeNotify();
    });
    _falseStartTimers[playerIndex] = [backTimer];
  }

  void _startFalseStartSequence(int playerIndex) {
    _cancelFalseStartTimersFor(playerIndex);

    // 1. Kunci HANYA tombol pemain ini dan panjangkan cakar sampai tepi luar jaring (maxReachBlocked).
    _penalizedPlayers[playerIndex] = true;
    _pawStates[playerIndex] = PawState.extendingToWeb;
    AppAudioService.instance.playSfx(SfxType.error);
    _safeNotify();

    // 2. Cakar berhenti tepat di tepi luar jaring lalu bergetar cepat kiri-kanan.
    final shakeTimer = Timer(extendToWebDuration, () {
      if (_isDisposed || _pawStates[playerIndex] != PawState.extendingToWeb) {
        return;
      }
      _pawStates[playerIndex] = PawState.shakingAtWeb;
      _safeNotify();
    });

    // 3. Cakar ditarik balik LEBIH LAMBAT dari tarikan normal.
    final retractTimer = Timer(
      extendToWebDuration + shakeAtWebDuration,
      () {
        if (_isDisposed || _pawStates[playerIndex] != PawState.shakingAtWeb) {
          return;
        }
        _pawStates[playerIndex] = PawState.retractingSlowly;
        _safeNotify();
      },
    );

    // 4. Cakar kembali ke posisi awal; buka kembali kunci tombol pemain ini.
    final idleTimer = Timer(
      extendToWebDuration + shakeAtWebDuration + slowRetractDuration,
      () {
        if (_isDisposed) return;
        _penalizedPlayers[playerIndex] = false;
        if (_pawStates[playerIndex] == PawState.retractingSlowly) {
          _pawStates[playerIndex] = PawState.idle;
        }
        _safeNotify();
      },
    );

    _falseStartTimers[playerIndex] = [shakeTimer, retractTimer, idleTimer];
  }

  void stopTimers() {
    _cancelAllTimers();
  }

  void _cancelFalseStartTimersFor(int playerIndex) {
    final timers = _falseStartTimers.remove(playerIndex);
    if (timers != null) {
      for (final t in timers) {
        t.cancel();
      }
    }
  }

  void _clearAllFalseStartTimers() {
    for (final timers in _falseStartTimers.values) {
      for (final t in timers) {
        t.cancel();
      }
    }
    _falseStartTimers.clear();
  }

  void _clearRoundTimers() {
    for (final t in _roundTimers) {
      t.cancel();
    }
    _roundTimers.clear();
  }

  void _cancelAllTimers() {
    _waitTimer?.cancel();
    _waitTimer = null;
    _clearRoundTimers();
    _clearAllFalseStartTimers();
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
