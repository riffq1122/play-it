import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Efek suara (SFX) taktil bergaya clay untuk tombol UI dan aksi gameplay.
enum SfxType {
  tap('audio/sfx_tap.wav', 0.85, minIntervalMs: 40),
  toggleOn('audio/sfx_toggle_on.wav', 0.85, minIntervalMs: 50),
  toggleOff('audio/sfx_toggle_off.wav', 0.85, minIntervalMs: 50),
  gameStart('audio/sfx_game_start.wav', 0.90, minIntervalMs: 150),
  move('audio/sfx_move.wav', 0.85, minIntervalMs: 50),
  wall('audio/sfx_wall.wav', 0.90, minIntervalMs: 70),
  error('audio/sfx_error.wav', 0.88, minIntervalMs: 90),
  tick('audio/sfx_tick.wav', 0.72, minIntervalMs: 36),
  cardFlip('audio/sfx_card_flip.wav', 0.85, minIntervalMs: 80),
  grab('audio/sfx_grab.wav', 0.95, minIntervalMs: 90),
  whoosh('audio/sfx_whoosh.wav', 0.80, minIntervalMs: 70),
  alert('audio/sfx_alert.wav', 0.92, minIntervalMs: 120),
  eliminate('audio/sfx_eliminate.wav', 0.90, minIntervalMs: 150),
  star('audio/sfx_star.wav', 0.92, minIntervalMs: 120),
  capture('audio/sfx_capture.wav', 0.95, minIntervalMs: 140),
  victory('audio/sfx_victory.wav', 0.95, minIntervalMs: 250);

  const SfxType(
    this.assetPath,
    this.defaultVolume, {
    this.minIntervalMs = 0,
  });

  /// Path relatif terhadap direktori `assets/`.
  final String assetPath;

  /// Volume default SFX ini.
  final double defaultVolume;

  /// Jeda minimum antar pemutaran SFX sejenis agar tidak saling bertumpuk.
  final int minIntervalMs;
}

/// Abstraksi backend pemutar SFX agar [AppAudioService] mudah diuji unit test.
abstract class AudioBackend {
  Future<void> preload(List<String> assetPaths);
  Future<void> playSfx(String assetPath, double volume);
  Future<void> dispose();
}

/// Implementasi ringan [AudioBackend] khusus SFX menggunakan `audioplayers`.
///
/// - Memakai satu [AudioPlayer] per aset SFX pada `PlayerMode.lowLatency`
///   (`SoundPool` bersama di Android) dengan `ReleaseMode.stop` dan `AssetSource`
///   agar setiap `soundId` dimuat sekali ke RAM native dan tidak pernah di-unload.
/// - Memanggil `stop()` lalu `resume()` pada pemutaran berikutnya karena
///   `SoundPoolPlayer` tidak mereset `streamId` otomatis setelah bunyi selesai.
/// - Memakai `AndroidAudioFocus.none` + `AVAudioSessionCategory.ambient`
///   sehingga tidak mengganggu musik lain di perangkat pengguna.
class AudioPlayersBackend implements AudioBackend {
  AudioPlayersBackend();

  final Map<String, AudioPlayer> _playersByAsset = <String, AudioPlayer>{};
  final Map<String, Future<AudioPlayer?>> _initFutures =
      <String, Future<AudioPlayer?>>{};
  final Map<String, double> _lastVolumeByAsset = <String, double>{};
  bool _pluginUnavailable = false;

  static final AudioContext _sfxContext = AudioContext(
    android: const AudioContextAndroid(
      isSpeakerphoneOn: false,
      stayAwake: false,
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.game,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(
      category: AVAudioSessionCategory.ambient,
    ),
  );

  bool get _useAndroidSoundPool =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  bool _isBindingReady() {
    try {
      ServicesBinding.instance;
      return true;
    } on Object {
      return false;
    }
  }

  Future<AudioPlayer?> _createPlayer(
    String assetPath,
    double volume, {
    required bool autoPlay,
  }) async {
    if (_pluginUnavailable || !_isBindingReady()) {
      _initFutures.remove(assetPath);
      return null;
    }
    try {
      final mode = _useAndroidSoundPool
          ? PlayerMode.lowLatency
          : PlayerMode.mediaPlayer;
      final safeId = assetPath.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_');
      final player = AudioPlayer(playerId: 'playit_$safeId');
      await player.setAudioContext(_sfxContext);
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setPlayerMode(mode);
      final clampedVol = volume.clamp(0.0, 1.0);
      if (autoPlay) {
        await player.play(AssetSource(assetPath), volume: clampedVol);
      } else {
        await player.setVolume(clampedVol);
        await player.setSource(AssetSource(assetPath));
      }
      _playersByAsset[assetPath] = player;
      _lastVolumeByAsset[assetPath] = clampedVol;
      return player;
    } on MissingPluginException {
      _pluginUnavailable = true;
      _initFutures.remove(assetPath);
      return null;
    } on Object {
      _initFutures.remove(assetPath);
      return null;
    }
  }

  Future<AudioPlayer?> _ensurePlayer(
    String assetPath,
    double volume, {
    bool autoPlay = false,
  }) {
    final existing = _playersByAsset[assetPath];
    if (existing != null) {
      return Future<AudioPlayer?>.value(existing);
    }
    return _initFutures.putIfAbsent(
      assetPath,
      () => _createPlayer(assetPath, volume, autoPlay: autoPlay),
    );
  }

  @override
  Future<void> preload(List<String> assetPaths) async {
    if (_pluginUnavailable || !_isBindingReady()) return;
    for (final assetPath in assetPaths) {
      if (_pluginUnavailable) return;
      try {
        // Salin aset WAV ke temp cache audioplayers satu kali saat Splash.
        // Di lingkungan test tanpa plugin, langsung melempar MissingPluginException
        // tanpa menggantung FakeAsync.
        await AudioCache.instance.load(assetPath);
        await _ensurePlayer(assetPath, 0.85);
      } on MissingPluginException {
        _pluginUnavailable = true;
        return;
      } on Object {
        // Lewati jika aset tidak tersedia di lingkungan terbatas.
      }
    }
  }

  @override
  Future<void> playSfx(String assetPath, double volume) async {
    if (_pluginUnavailable || !_isBindingReady()) return;
    final clampedVol = volume.clamp(0.0, 1.0);
    final existing = _playersByAsset[assetPath];
    if (existing == null) {
      await _ensurePlayer(assetPath, clampedVol, autoPlay: true);
      return;
    }
    try {
      if (_lastVolumeByAsset[assetPath] != clampedVol) {
        await existing.setVolume(clampedVol);
        _lastVolumeByAsset[assetPath] = clampedVol;
      }
      if (_useAndroidSoundPool) {
        // Di Android SoundPoolPlayer, stop() mereset streamId -> null agar
        // resume() selalu memicu soundPool.play(soundId) dari awal secara instan.
        await existing.stop();
        await existing.resume();
      } else {
        await existing.stop();
        await existing.play(AssetSource(assetPath), volume: clampedVol);
      }
    } on MissingPluginException {
      _pluginUnavailable = true;
    } on Object {
      // Abaikan kegagalan audio platform agar tidak mengganggu alur permainan.
    }
  }

  @override
  Future<void> dispose() async {
    try {
      for (final p in _playersByAsset.values) {
        await p.dispose();
      }
      _playersByAsset.clear();
      _initFutures.clear();
      _lastVolumeByAsset.clear();
    } on Object {
      // Abaikan error saat dispose.
    }
  }
}

/// Pengelola terpusat khusus efek suara (SFX) ringan untuk PLAYiT.
///
/// Terhubung dengan `SettingsController.soundEnabled` dan bebas streaming BGM
/// agar aplikasi tetap ringan, responsif, dan hemat baterai/memori.
class AppAudioService {
  AppAudioService({
    AudioBackend? backend,
    DateTime Function()? clock,
  }) : _backend = backend ?? AudioPlayersBackend(),
       _clock = clock ?? DateTime.now;

  static final AppAudioService instance = AppAudioService();

  /// Semua path aset SFX untuk keperluan preloading & validasi.
  static List<String> get allAudioAssetPaths => <String>[
    for (final s in SfxType.values) 'assets/${s.assetPath}',
  ];

  final AudioBackend _backend;
  final DateTime Function() _clock;
  final Map<SfxType, DateTime> _lastSfxPlayedAt = <SfxType, DateTime>{};

  bool _enabled = true;
  bool _isPreloaded = false;

  bool get isEnabled => _enabled;
  bool get isPreloaded => _isPreloaded;

  /// Memuat seluruh SFX kecil ke cache & SoundPool satu kali saat startup/splash.
  Future<void> preloadSfx() async {
    if (_isPreloaded) return;
    _isPreloaded = true;
    await _backend.preload([
      for (final s in SfxType.values) s.assetPath,
    ]);
  }

  /// Mengaktifkan atau mematikan seluruh SFX sesuai pengaturan suara.
  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  /// Memutar efek suara [type] sekali jika pengaturan suara aktif.
  void playSfx(SfxType type, {double? volume}) {
    if (!_enabled) return;

    if (type.minIntervalMs > 0) {
      final now = _clock();
      final last = _lastSfxPlayedAt[type];
      if (last != null &&
          now.difference(last).inMilliseconds < type.minIntervalMs) {
        return;
      }
      _lastSfxPlayedAt[type] = now;
    }

    unawaited(_backend.playSfx(type.assetPath, volume ?? type.defaultVolume));
  }

  Future<void> dispose() async {
    _isPreloaded = false;
    await _backend.dispose();
  }
}
