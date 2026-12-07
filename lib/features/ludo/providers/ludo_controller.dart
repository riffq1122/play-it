import 'package:flutter/foundation.dart';

import '../../../core/services/app_audio_service.dart';
import '../../../core/strings/ludo_strings.dart';
import '../models/ludo_models.dart';

class LudoController extends ChangeNotifier {
  LudoController();

  static const int minPlayers = 2;
  static const int maxPlayers = 4;
  static const List<int> playerCountOptions = [2, 3, 4];

  int _playerCount = minPlayers;
  final List<String> _playerNames = [
    LudoStrings.defaultPlayerName(1),
    LudoStrings.defaultPlayerName(2),
    LudoStrings.defaultPlayerName(3),
    LudoStrings.defaultPlayerName(4),
  ];
  bool _challengesEnabled = false;
  LudoChallengeType _challengeType = LudoChallengeType.tod;
  LudoGameConfig? _activeConfig;

  // --- Getters Setup ---
  int get playerCount => _playerCount;
  bool get challengesEnabled => _challengesEnabled;
  LudoChallengeType get challengeType => _challengeType;
  LudoGameConfig? get activeConfig => _activeConfig;

  List<String> get activePlayerNames =>
      List<String>.unmodifiable(_playerNames.take(_playerCount));

  List<LudoPlayerColor> get activePlayerColors =>
      LudoPlayerColor.forPlayerCount(_playerCount);

  /// Mengembalikan himpunan indeks pemain aktif yang memiliki nama kembar (case-insensitive).
  Set<int> get duplicateNameIndexes {
    final seen = <String, int>{};
    final duplicates = <int>{};
    for (var i = 0; i < _playerCount; i++) {
      final normalized = _effectiveName(i).toLowerCase();
      if (seen.containsKey(normalized)) {
        duplicates.add(seen[normalized]!);
        duplicates.add(i);
      } else {
        seen[normalized] = i;
      }
    }
    return duplicates;
  }

  bool get canStartGame => duplicateNameIndexes.isEmpty;

  String _effectiveName(int index) {
    final raw = _playerNames[index].trim();
    return raw.isEmpty ? LudoStrings.defaultPlayerName(index + 1) : raw;
  }

  // --- Mutators Setup ---
  void setPlayerCount(int count) {
    if (count < minPlayers || count > maxPlayers) return;
    if (_playerCount == count) return;
    _playerCount = count;
    notifyListeners();
  }

  void updatePlayerName(int index, String name) {
    if (index < 0 || index >= _playerNames.length) return;
    if (_playerNames[index] == name) return;
    _playerNames[index] = name;
    notifyListeners();
  }

  void setChallengesEnabled(bool enabled) {
    if (_challengesEnabled == enabled) return;
    _challengesEnabled = enabled;
    notifyListeners();
  }

  void setChallengeType(LudoChallengeType type) {
    if (_challengeType == type) return;
    _challengeType = type;
    notifyListeners();
  }

  /// Membangun konfigurasi sesi Ludo saat ini dari state halaman setup.
  LudoGameConfig buildGameConfig() {
    final colors = activePlayerColors;
    final players = List<LudoPlayerConfig>.generate(_playerCount, (index) {
      return LudoPlayerConfig(
        index: index,
        name: _effectiveName(index),
        color: colors[index],
      );
    });
    return LudoGameConfig(
      players: List<LudoPlayerConfig>.unmodifiable(players),
      challengesEnabled: _challengesEnabled,
      challengeType: _challengeType,
    );
  }

  /// Menyimpan konfigurasi permainan yang akan dimulai dan memutar SFX mulai.
  LudoGameConfig startSession() {
    final config = buildGameConfig();
    _activeConfig = config;
    AppAudioService.instance.playSfx(SfxType.gameStart);
    notifyListeners();
    return config;
  }

  /// Mereset opsi halaman Setup ke nilai default (2 pemain, tantangan OFF).
  void resetSetupDefaults() {
    _playerCount = minPlayers;
    for (var i = 0; i < _playerNames.length; i++) {
      _playerNames[i] = LudoStrings.defaultPlayerName(i + 1);
    }
    _challengesEnabled = false;
    _challengeType = LudoChallengeType.tod;
    _activeConfig = null;
    notifyListeners();
  }
}
