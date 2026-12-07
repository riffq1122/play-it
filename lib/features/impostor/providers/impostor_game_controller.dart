import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../core/services/app_audio_service.dart';
import '../logic/game_rules.dart';
import '../logic/role_assigner.dart';
import '../models/game_settings.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../models/role.dart';
import '../models/word_pair.dart';
import '../widgets/challenge_selector.dart';

class ImpostorGameController extends ChangeNotifier {
  ImpostorGameController({Random? random})
    : _random = random ?? Random(),
      _roleAssigner = RoleAssigner(random);

  final Random _random;
  final RoleAssigner _roleAssigner;

  GameState _state = const GameState();
  GameState get state => _state;

  // Draft setup state
  int _playerCount = RoleAssigner.minPlayers;
  RoleMode _roleMode = RoleMode.auto;
  int _customImpostor = 1;
  int _customMrWhite = 1;
  int? _savedCustomImpostor;
  int? _savedCustomMrWhite;

  final List<String> _draftNames = List<String>.generate(
    RoleAssigner.maxPlayers,
    (index) => 'Player ${index + 1}',
  );
  bool _challengesEnabled = false;
  ChallengeType _challengeType = ChallengeType.tod;

  int get playerCount => _playerCount;
  RoleMode get roleMode => _roleMode;

  RoleCount get roleCount {
    if (_roleMode == RoleMode.auto) {
      return RoleDistribution.auto(_playerCount);
    }
    return RoleDistribution.custom(
      _playerCount,
      _customImpostor,
      _customMrWhite,
    );
  }

  List<String> get compositionErrors {
    if (_roleMode == RoleMode.auto) return const [];
    return RoleValidator.validate(roleCount);
  }

  bool get isCompositionRisky => compositionErrors.isNotEmpty;

  List<String> get activePlayerNames =>
      List.unmodifiable(_draftNames.take(_playerCount));
  bool get challengesEnabled => _challengesEnabled;
  ChallengeType get challengeType => _challengeType;

  Set<int> get duplicateNameIndexes =>
      GameRules.duplicateNameIndexes(activePlayerNames);

  bool get canStartGame => duplicateNameIndexes.isEmpty && !isCompositionRisky;

  /// Mengubah jumlah pemain (3..12).
  /// Mengembalikan `true` jika komposisi di mode Kustom dikoreksi otomatis
  /// karena jumlah pemain berubah.
  bool setPlayerCount(int count) {
    final clamped = count.clamp(
      RoleAssigner.minPlayers,
      RoleAssigner.maxPlayers,
    );
    if (clamped == _playerCount) return false;
    _playerCount = clamped;

    var adjusted = false;
    if (_roleMode == RoleMode.custom) {
      final current = RoleDistribution.custom(
        _playerCount,
        _customImpostor,
        _customMrWhite,
      );
      if (!RoleValidator.isValid(current)) {
        final result = RoleDistribution.adjustForPlayerCount(
          _playerCount,
          _customImpostor,
          _customMrWhite,
        );
        _customImpostor = result.count.impostor;
        _customMrWhite = result.count.mrWhite;
        _savedCustomImpostor = _customImpostor;
        _savedCustomMrWhite = _customMrWhite;
        adjusted = result.wasAdjusted;
      }
    }

    notifyListeners();
    return adjusted;
  }

  /// Mengubah mode pembagian peran (Otomatis / Kustom).
  /// - Otomatis -> Kustom: jika belum ada nilai kustom yang disimpan, gunakan
  ///   komposisi otomatis saat itu; jika sudah ada nilai kustom yang disimpan,
  ///   pakai kembali nilai kustom tersebut (dengan menjaga agar Civilian tidak negatif).
  /// - Kustom -> Otomatis: simpan nilai kustom saat ini.
  void setRoleMode(RoleMode mode) {
    if (_roleMode == mode) return;

    if (mode == RoleMode.custom) {
      if (_savedCustomImpostor != null && _savedCustomMrWhite != null) {
        _customImpostor = _savedCustomImpostor!;
        _customMrWhite = _savedCustomMrWhite!;
        // Pastikan Civilian tidak negatif jika jumlah pemain sempat dikurangi saat di Otomatis
        while (_playerCount - _customImpostor - _customMrWhite < 0) {
          if (_customMrWhite > 0) {
            _customMrWhite--;
          } else if (_customImpostor > 1) {
            _customImpostor--;
          } else {
            break;
          }
        }
      } else {
        final autoCounts = RoleDistribution.auto(_playerCount);
        _customImpostor = autoCounts.impostor;
        _customMrWhite = autoCounts.mrWhite;
      }
    } else {
      _savedCustomImpostor = _customImpostor;
      _savedCustomMrWhite = _customMrWhite;
    }

    _roleMode = mode;
    notifyListeners();
  }

  /// Mengatur jumlah Impostor pada mode Kustom (min 1, dan Civilian tidak boleh negatif).
  void setCustomImpostor(int count) {
    final maxAllowed = _playerCount - _customMrWhite;
    final clamped = count.clamp(1, maxAllowed < 1 ? 1 : maxAllowed);
    if (clamped == _customImpostor) return;
    _customImpostor = clamped;
    _savedCustomImpostor = _customImpostor;
    notifyListeners();
  }

  /// Mengatur jumlah Mr. White pada mode Kustom (min 0, dan Civilian tidak boleh negatif).
  void setCustomMrWhite(int count) {
    final maxAllowed = _playerCount - _customImpostor;
    final clamped = count.clamp(0, maxAllowed < 0 ? 0 : maxAllowed);
    if (clamped == _customMrWhite) return;
    _customMrWhite = clamped;
    _savedCustomMrWhite = _customMrWhite;
    notifyListeners();
  }

  void updatePlayerName(int index, String value) {
    if (index < 0 || index >= _draftNames.length) return;
    _draftNames[index] = value;
    notifyListeners();
  }

  void setChallengesEnabled(bool enabled) {
    if (_challengesEnabled == enabled) return;
    _challengesEnabled = enabled;
    notifyListeners();
  }

  void setChallengeType(ChallengeType type) {
    if (_challengeType == type) return;
    _challengeType = type;
    notifyListeners();
  }

  void startGame(WordPair pair) {
    if (!canStartGame) return;

    final normalizedNames = <String>[];
    for (var i = 0; i < _playerCount; i++) {
      final raw = _draftNames[i].trim();
      final effective = raw.isEmpty ? 'Player ${i + 1}' : raw;
      _draftNames[i] = effective;
      normalizedNames.add(effective);
    }

    final currentRoleCount = roleCount;
    final settings = GameSettings(
      playerNames: List.unmodifiable(normalizedNames),
      roleMode: _roleMode,
      roleCount: currentRoleCount,
      challengesEnabled: _challengesEnabled,
      challengeType: _challengeType,
    );

    final assignment = _roleAssigner.assign(
      normalizedNames,
      pair,
      counts: currentRoleCount,
    );
    final clueOrder = GameRules.clueOrder(assignment.players, _random);

    _state = GameState(
      phase: GamePhase.reveal,
      settings: settings,
      players: assignment.players,
      civilianWord: assignment.civilianWord,
      impostorWord: assignment.impostorWord,
      round: 1,
      revealIndex: 0,
      clueOrder: clueOrder,
    );
    AppAudioService.instance.playSfx(SfxType.gameStart);
    notifyListeners();
  }

  /// Dipanggil saat pemain menekan "Sembunyikan & Lanjut" pada layar pembagian kata.
  /// Mengembalikan `true` jika semua pemain sudah melihat kata dan siap masuk ke diskusi.
  bool advanceRevealOrStartDiscussion() {
    if (_state.isLastRevealPlayer) {
      _state = _state.copyWith(phase: GamePhase.discussion);
      notifyListeners();
      return true;
    }

    _state = _state.copyWith(revealIndex: _state.revealIndex + 1);
    notifyListeners();
    return false;
  }

  void startVoting() {
    _state = _state.copyWith(phase: GamePhase.voting);
    notifyListeners();
  }

  /// Melewati voting pada ronde saat ini tanpa mengeliminasi pemain mana pun,
  /// lalu langsung melanjutkan ke ronde berikutnya.
  void skipVote() {
    final nextRound = _state.round + 1;
    final nextClueOrder = GameRules.clueOrder(_state.alivePlayers, _random);

    _state = _state.copyWith(
      phase: GamePhase.discussion,
      round: nextRound,
      clueOrder: nextClueOrder,
      clearLastEliminated: true,
      awaitingMrWhiteGuess: false,
      clearMrWhiteGuess: true,
    );
    notifyListeners();
  }

  void eliminatePlayer(int playerId) {
    final updatedPlayers = GameRules.eliminate(_state.players, playerId);
    final eliminatedPlayer = updatedPlayers.firstWhere((p) => p.id == playerId);

    if (eliminatedPlayer.role == Role.mrWhite) {
      _state = _state.copyWith(
        phase: GamePhase.elimination,
        players: updatedPlayers,
        lastEliminatedId: playerId,
        awaitingMrWhiteGuess: true,
        clearMrWhiteGuess: true,
        clearWinner: true,
        challengeQueue: const <Player>[],
      );
      AppAudioService.instance.playSfx(SfxType.eliminate);
      notifyListeners();
      return;
    }

    final winner = GameRules.checkWinner(updatedPlayers);
    final queue = winner != null
        ? GameRules.losers(updatedPlayers, winner)
        : const <Player>[];

    _state = _state.copyWith(
      phase: GamePhase.elimination,
      players: updatedPlayers,
      lastEliminatedId: playerId,
      awaitingMrWhiteGuess: false,
      clearMrWhiteGuess: true,
      winner: winner,
      clearWinner: winner == null,
      challengeQueue: queue,
    );
    AppAudioService.instance.playSfx(SfxType.eliminate);
    notifyListeners();
  }

  /// Memproses tebakan kata Civilian dari Mr. White yang baru saja tereliminasi.
  /// Mengembalikan `true` jika tebakannya benar.
  bool submitMrWhiteGuess(String guess) {
    final isCorrect = GameRules.checkMrWhiteGuess(guess, _state.civilianWord);
    final winner = GameRules.checkWinner(
      _state.players,
      mrWhiteGuessedCorrectly: isCorrect,
    );
    final queue = winner != null
        ? GameRules.losers(_state.players, winner)
        : const <Player>[];

    _state = _state.copyWith(
      awaitingMrWhiteGuess: false,
      mrWhiteGuessCorrect: isCorrect,
      winner: winner,
      clearWinner: winner == null,
      challengeQueue: queue,
    );
    AppAudioService.instance.playSfx(
      isCorrect ? SfxType.victory : SfxType.error,
    );
    notifyListeners();
    return isCorrect;
  }

  /// Melanjutkan setelah layar pengungkapan eliminasi:
  /// - Jika sudah ada pemenang -> pindah ke `GamePhase.result` dan kembalikan `true`.
  /// - Jika belum -> lanjut ke ronde diskusi berikutnya dan kembalikan `false`.
  bool continueAfterElimination() {
    if (_state.winner != null) {
      _state = _state.copyWith(phase: GamePhase.result);
      AppAudioService.instance.playSfx(SfxType.victory);
      notifyListeners();
      return true;
    }

    final nextRound = _state.round + 1;
    final nextClueOrder = GameRules.clueOrder(_state.alivePlayers, _random);

    _state = _state.copyWith(
      phase: GamePhase.discussion,
      round: nextRound,
      clueOrder: nextClueOrder,
      clearLastEliminated: true,
      awaitingMrWhiteGuess: false,
      clearMrWhiteGuess: true,
    );
    notifyListeners();
    return false;
  }

  void startChallenges() {
    _state = _state.copyWith(
      phase: GamePhase.challenge,
      currentChallengeIndex: 0,
    );
    notifyListeners();
  }

  /// Melanjutkan ke pemain kalah berikutnya di antrean tantangan.
  /// Mengembalikan `true` jika masih ada pemain berikutnya, atau `false` jika selesai.
  bool advanceChallengeTurn() {
    if (_state.isLastChallengePlayer) {
      return false;
    }
    _state = _state.copyWith(
      currentChallengeIndex: _state.currentChallengeIndex + 1,
    );
    notifyListeners();
    return true;
  }

  void restartSamePlayers(WordPair pair) {
    final names = _state.settings.playerNames;
    final assignment = _roleAssigner.assign(
      names,
      pair,
      counts: _state.settings.roleCount,
    );
    final clueOrder = GameRules.clueOrder(assignment.players, _random);

    _state = GameState(
      phase: GamePhase.reveal,
      settings: _state.settings,
      players: assignment.players,
      civilianWord: assignment.civilianWord,
      impostorWord: assignment.impostorWord,
      round: 1,
      revealIndex: 0,
      clueOrder: clueOrder,
    );
    AppAudioService.instance.playSfx(SfxType.gameStart);
    notifyListeners();
  }

  void resetToSetup() {
    _state = GameState(
      phase: GamePhase.setup,
      settings: _state.settings,
    );
    notifyListeners();
  }
}
