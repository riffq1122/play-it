import 'dart:math';

import 'package:flutter/foundation.dart';

import '../logic/game_rules.dart';
import '../logic/role_assigner.dart';
import '../models/game_settings.dart';
import '../models/game_state.dart';
import '../models/player.dart';
import '../models/role.dart';
import '../models/word_pair.dart';

class ImpostorGameController extends ChangeNotifier {
  ImpostorGameController({Random? random})
    : _random = random ?? Random(),
      _roleAssigner = RoleAssigner(random);

  final Random _random;
  final RoleAssigner _roleAssigner;

  GameState _state = const GameState();
  GameState get state => _state;

  // Draft setup state
  int _playerCount = 4;
  final List<String> _draftNames = List<String>.generate(
    RoleAssigner.maxPlayers,
    (index) => 'Player ${index + 1}',
  );
  bool _challengesEnabled = false;
  ChallengeType _challengeType = ChallengeType.spinWheel;

  int get playerCount => _playerCount;
  List<String> get activePlayerNames =>
      List.unmodifiable(_draftNames.take(_playerCount));
  bool get challengesEnabled => _challengesEnabled;
  ChallengeType get challengeType => _challengeType;

  Set<int> get duplicateNameIndexes =>
      GameRules.duplicateNameIndexes(activePlayerNames);

  bool get canStartGame => duplicateNameIndexes.isEmpty;

  void setPlayerCount(int count) {
    final clamped = count.clamp(
      RoleAssigner.minPlayers,
      RoleAssigner.maxPlayers,
    );
    if (clamped == _playerCount) return;
    _playerCount = clamped;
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
    final normalizedNames = <String>[];
    for (var i = 0; i < _playerCount; i++) {
      final raw = _draftNames[i].trim();
      final effective = raw.isEmpty ? 'Player ${i + 1}' : raw;
      _draftNames[i] = effective;
      normalizedNames.add(effective);
    }

    final settings = GameSettings(
      playerNames: List.unmodifiable(normalizedNames),
      challengesEnabled: _challengesEnabled,
      challengeType: _challengeType,
    );

    final assignment = _roleAssigner.assign(normalizedNames, pair);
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

  void eliminatePlayer(int playerId) {
    final updatedPlayers = GameRules.eliminate(_state.players, playerId);
    final winner = GameRules.checkWinner(updatedPlayers);
    final queue = winner != null
        ? GameRules.losers(updatedPlayers, winner)
        : const <Player>[];

    _state = _state.copyWith(
      phase: GamePhase.elimination,
      players: updatedPlayers,
      lastEliminatedId: playerId,
      winner: winner,
      challengeQueue: queue,
      currentChallengeIndex: 0,
    );
    notifyListeners();
  }

  /// Melanjutkan setelah layar pengungkapan eliminasi:
  /// - Jika sudah ada pemenang -> pindah ke `GamePhase.result` dan kembalikan `true`.
  /// - Jika belum -> lanjut ke ronde diskusi berikutnya dan kembalikan `false`.
  bool continueAfterElimination() {
    if (_state.winner != null) {
      _state = _state.copyWith(phase: GamePhase.result);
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

  /// Beralih ke pemain kalah berikutnya dalam antrian tantangan.
  /// Mengembalikan `true` jika seluruh pemain kalah telah menyelesaikan gilirannya.
  bool nextChallengeTurn() {
    if (_state.isLastChallengePlayer) {
      return true;
    }
    _state = _state.copyWith(
      currentChallengeIndex: _state.currentChallengeIndex + 1,
    );
    notifyListeners();
    return false;
  }

  void restartSamePlayers(WordPair pair) {
    final names = _state.settings.playerNames;
    final assignment = _roleAssigner.assign(names, pair);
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
