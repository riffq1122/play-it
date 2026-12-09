import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/features/impostor/models/role.dart';
import 'package:play_it_app/features/impostor/models/word_pair.dart';
import 'package:play_it_app/features/impostor/providers/impostor_game_controller.dart';

void main() {
  group('ImpostorGameController Mode & Flow Tests', () {
    test('Auto <-> Custom mode preserves custom values and auto-adjusts when player count shrinks', () {
      final controller = ImpostorGameController(random: Random(10));
      expect(controller.playerCount, 3);
      expect(controller.state.settings.playerNames.length, 3);

      controller.setPlayerCount(8);

      // Default is Auto: 8 players -> 5 Civ, 2 Imp, 1 MW
      expect(controller.roleMode, equals(RoleMode.auto));
      expect(controller.roleCount.civilian, 5);
      expect(controller.roleCount.impostor, 2);
      expect(controller.roleCount.mrWhite, 1);

      // Switch Auto -> Custom: initial custom values equal current Auto composition
      controller.setRoleMode(RoleMode.custom);
      expect(controller.roleMode, equals(RoleMode.custom));
      expect(controller.roleCount.impostor, 2);
      expect(controller.roleCount.mrWhite, 1);

      // Modify custom values: Impostor = 3, Mr. White = 1 (Civilian = 4)
      controller.setCustomImpostor(3);
      controller.setCustomMrWhite(1);
      expect(controller.roleCount.civilian, 4);
      expect(controller.isCompositionRisky, isFalse);

      // Switch Custom -> Auto -> Custom: custom values (3 Imp, 1 MW) are preserved
      controller.setRoleMode(RoleMode.auto);
      expect(controller.roleCount.impostor, 2);
      expect(controller.roleCount.mrWhite, 1);

      controller.setRoleMode(RoleMode.custom);
      expect(controller.roleCount.impostor, 3);
      expect(controller.roleCount.mrWhite, 1);

      // Shrink player count to 4 while in Custom mode -> auto-corrects and returns true
      final wasAdjusted = controller.setPlayerCount(4);
      expect(wasAdjusted, isTrue);
      expect(controller.isCompositionRisky, isFalse);
      expect(controller.roleCount.total, 4);
    });

    test('Full flow with Mr. White guess, victory conditions, and challenge placeholder phase', () {
      final controller = ImpostorGameController(random: Random(10));
      controller.setPlayerCount(4); // Auto: 2 Civ, 1 Imp, 1 MW
      controller.setChallengesEnabled(true);

      controller.startGame(const WordPair(first: 'Kopi', second: 'Teh'));
      expect(controller.state.phase, equals(GamePhase.reveal));
      expect(controller.state.players.length, 4);

      // Reveal for all 4 players
      expect(controller.advanceRevealOrStartDiscussion(), isFalse);
      expect(controller.advanceRevealOrStartDiscussion(), isFalse);
      expect(controller.advanceRevealOrStartDiscussion(), isFalse);
      expect(controller.advanceRevealOrStartDiscussion(), isTrue);
      expect(controller.state.phase, equals(GamePhase.discussion));

      // Go to voting and eliminate Mr. White first
      controller.startVoting();
      final mrWhite = controller.state.alivePlayers.firstWhere(
        (p) => p.role == Role.mrWhite,
      );
      controller.eliminatePlayer(mrWhite.id);
      expect(controller.state.phase, equals(GamePhase.elimination));
      expect(controller.state.awaitingMrWhiteGuess, isTrue);
      expect(controller.state.winner, isNull);

      // Mr. White submits a wrong guess -> game continues
      final guessedRight = controller.submitMrWhiteGuess('SalahTebak');
      expect(guessedRight, isFalse);
      expect(controller.state.awaitingMrWhiteGuess, isFalse);
      expect(controller.state.winner, isNull);

      // Continue to Round 2
      expect(controller.continueAfterElimination(), isFalse);
      expect(controller.state.phase, equals(GamePhase.discussion));
      expect(controller.state.round, 2);

      // Eliminate Impostor -> Civilians win!
      controller.startVoting();
      final impostor = controller.state.alivePlayers.firstWhere(
        (p) => p.role == Role.impostor,
      );
      controller.eliminatePlayer(impostor.id);
      expect(controller.state.winner, equals(Winner.civilian));
      expect(controller.state.challengeQueue.length, 2); // Impostor + Mr. White

      expect(controller.continueAfterElimination(), isTrue);
      expect(controller.state.phase, equals(GamePhase.result));

      // Enter challenge placeholder phase
      controller.startChallenges();
      expect(controller.state.phase, equals(GamePhase.challenge));
    });

    test('skipVote advances round, keeps all alive players intact, and returns to discussion phase', () {
      final controller = ImpostorGameController(random: Random(10));
      controller.setPlayerCount(4);
      controller.startGame(const WordPair(first: 'Kopi', second: 'Teh'));

      for (var i = 0; i < 4; i++) {
        controller.advanceRevealOrStartDiscussion();
      }
      expect(controller.state.phase, equals(GamePhase.discussion));
      expect(controller.state.round, 1);

      controller.startVoting();
      expect(controller.state.phase, equals(GamePhase.voting));

      controller.skipVote();
      expect(controller.state.phase, equals(GamePhase.discussion));
      expect(controller.state.round, 2);
      expect(controller.state.alivePlayers.length, 4);
      expect(controller.state.lastEliminatedId, isNull);
      expect(controller.state.winner, isNull);
    });
  });
}
