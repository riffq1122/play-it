import 'package:flutter/foundation.dart';

import 'game_settings.dart';
import 'player.dart';
import 'role.dart';

@immutable
class GameState {
  const GameState({
    this.phase = GamePhase.setup,
    this.settings = const GameSettings(
      playerNames: ['Player 1', 'Player 2', 'Player 3', 'Player 4'],
    ),
    this.players = const [],
    this.civilianWord = '',
    this.impostorWord = '',
    this.round = 1,
    this.revealIndex = 0,
    this.lastEliminatedId,
    this.awaitingMrWhiteGuess = false,
    this.mrWhiteGuessCorrect,
    this.winner,
    this.clueOrder = const [],
    this.challengeQueue = const [],
    this.currentChallengeIndex = 0,
  });

  final GamePhase phase;
  final GameSettings settings;
  final List<Player> players;
  final String civilianWord;
  final String impostorWord;
  final int round;
  final int revealIndex;
  final int? lastEliminatedId;
  final bool awaitingMrWhiteGuess;
  final bool? mrWhiteGuessCorrect;
  final Winner? winner;
  final List<Player> clueOrder;
  final List<Player> challengeQueue;
  final int currentChallengeIndex;

  List<Player> get alivePlayers =>
      players.where((p) => p.isAlive).toList(growable: false);

  Player? get currentRevealPlayer =>
      (revealIndex >= 0 && revealIndex < players.length)
          ? players[revealIndex]
          : null;

  bool get isLastRevealPlayer => revealIndex == players.length - 1;

  Player? get lastEliminatedPlayer {
    if (lastEliminatedId == null) return null;
    for (final p in players) {
      if (p.id == lastEliminatedId) return p;
    }
    return null;
  }

  Player? get currentChallengePlayer =>
      (currentChallengeIndex >= 0 &&
              currentChallengeIndex < challengeQueue.length)
          ? challengeQueue[currentChallengeIndex]
          : null;

  bool get isLastChallengePlayer =>
      currentChallengeIndex >= challengeQueue.length - 1;

  GameState copyWith({
    GamePhase? phase,
    GameSettings? settings,
    List<Player>? players,
    String? civilianWord,
    String? impostorWord,
    int? round,
    int? revealIndex,
    int? lastEliminatedId,
    bool clearLastEliminated = false,
    bool? awaitingMrWhiteGuess,
    bool? mrWhiteGuessCorrect,
    bool clearMrWhiteGuess = false,
    Winner? winner,
    bool clearWinner = false,
    List<Player>? clueOrder,
    List<Player>? challengeQueue,
    int? currentChallengeIndex,
  }) {
    return GameState(
      phase: phase ?? this.phase,
      settings: settings ?? this.settings,
      players: players ?? this.players,
      civilianWord: civilianWord ?? this.civilianWord,
      impostorWord: impostorWord ?? this.impostorWord,
      round: round ?? this.round,
      revealIndex: revealIndex ?? this.revealIndex,
      lastEliminatedId: clearLastEliminated
          ? null
          : (lastEliminatedId ?? this.lastEliminatedId),
      awaitingMrWhiteGuess: awaitingMrWhiteGuess ?? this.awaitingMrWhiteGuess,
      mrWhiteGuessCorrect: clearMrWhiteGuess
          ? null
          : (mrWhiteGuessCorrect ?? this.mrWhiteGuessCorrect),
      winner: clearWinner ? null : (winner ?? this.winner),
      clueOrder: clueOrder ?? this.clueOrder,
      challengeQueue: challengeQueue ?? this.challengeQueue,
      currentChallengeIndex:
          currentChallengeIndex ?? this.currentChallengeIndex,
    );
  }
}
