import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/features/impostor/models/role.dart';
import 'package:play_it_app/features/impostor/models/word_pair.dart';
import 'package:play_it_app/features/impostor/providers/impostor_game_controller.dart';

void main() {
  group('ImpostorGameController Full Flow Tests', () {
    test('Full flow from setup -> reveal -> discussion -> voting -> result -> challenge', () {
      final controller = ImpostorGameController(random: Random(10));
      controller.setPlayerCount(4);
      controller.setChallengesEnabled(true);
      controller.setChallengeType(ChallengeType.truthOrDare);

      controller.startGame(const WordPair(first: 'Kopi', second: 'Teh'));
      expect(controller.state.phase, equals(GamePhase.reveal));
      expect(controller.state.players.length, 4);

      // Reveal for all 4 players
      expect(controller.advanceRevealOrStartDiscussion(), isFalse);
      expect(controller.advanceRevealOrStartDiscussion(), isFalse);
      expect(controller.advanceRevealOrStartDiscussion(), isFalse);
      expect(controller.advanceRevealOrStartDiscussion(), isTrue);
      expect(controller.state.phase, equals(GamePhase.discussion));

      // Go to voting and eliminate a Civilian first
      controller.startVoting();
      expect(controller.state.phase, equals(GamePhase.voting));

      final firstCiv = controller.state.alivePlayers.firstWhere(
        (p) => p.role == Role.civilian,
      );
      controller.eliminatePlayer(firstCiv.id);
      expect(controller.state.phase, equals(GamePhase.elimination));
      expect(controller.state.winner, isNull);

      // Continue to Round 2
      expect(controller.continueAfterElimination(), isFalse);
      expect(controller.state.phase, equals(GamePhase.discussion));
      expect(controller.state.round, 2);

      // Eliminate another Civilian -> 2 players left -> Impostor wins!
      controller.startVoting();
      final secondCiv = controller.state.alivePlayers.firstWhere(
        (p) => p.role == Role.civilian,
      );
      controller.eliminatePlayer(secondCiv.id);
      expect(controller.state.winner, equals(Winner.impostor));
      expect(controller.state.challengeQueue.length, 3); // All 3 civilians

      expect(controller.continueAfterElimination(), isTrue);
      expect(controller.state.phase, equals(GamePhase.result));

      // Challenge turns for all 3 losing civilians
      controller.startChallenges();
      expect(controller.state.phase, equals(GamePhase.challenge));
      expect(controller.nextChallengeTurn(), isFalse);
      expect(controller.nextChallengeTurn(), isFalse);
      expect(controller.nextChallengeTurn(), isTrue);
    });
  });
}

