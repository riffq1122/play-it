import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
import 'package:play_it_app/core/strings/impostor_strings.dart';
import 'package:play_it_app/core/strings/tod_strings.dart';
import 'package:play_it_app/features/impostor/data/word_bank_repository.dart';
import 'package:play_it_app/features/impostor/models/role.dart';
import 'package:play_it_app/features/impostor/providers/impostor_game_controller.dart';
import 'package:play_it_app/features/impostor/providers/word_bank_controller.dart';
import 'package:play_it_app/features/tod/data/tod_bank_repository.dart';

void main() {
  setUp(() {
    WordBankRepository.setMockInitialValues({});
    TodBankRepository.setMockInitialValues({});
  });

  testWidgets(
    'End-to-end 3-player UI flow: Setup -> Word Reveal (including Mr. White) -> Play Screen -> Discussion -> Voting -> Elimination -> Result -> Challenge ToD',

    (tester) async {
      final gameController = ImpostorGameController(random: Random(1));
      expect(gameController.playerCount, 3);
      gameController.setChallengesEnabled(true);
      final wordBank = WordBankController();

      await tester.pumpWidget(
        PlayItApp(
          initialRoute: AppRoutes.impostor,
          gameController: gameController,
          wordBankController: wordBank,
        ),
      );
      await tester.pumpAndSettle();

      // Start Game (3 players Auto: 1 Civilian, 1 Impostor, 1 Mr. White)
      await tester.ensureVisible(find.text(ImpostorStrings.startGame));
      await tester.tap(find.text(ImpostorStrings.startGame));
      await tester.pumpAndSettle();

      // Player 1, 2, 3 reveal words
      var sawMrWhiteScreen = false;
      for (var i = 0; i < 3; i++) {
        expect(find.text(ImpostorStrings.showWordButton), findsOneWidget);
        await tester.tap(find.text(ImpostorStrings.showWordButton));
        await tester.pumpAndSettle();

        if (find
            .text(ImpostorStrings.mrWhiteNoWordMessage)
            .evaluate()
            .isNotEmpty) {
          sawMrWhiteScreen = true;
        }

        final nextLabel = i == 2
            ? ImpostorStrings.hideAndStartDiscussionButton
            : ImpostorStrings.hideAndNextButton;
        await tester.tap(find.text(nextLabel));
        await tester.pumpAndSettle();
      }
      expect(sawMrWhiteScreen, isTrue);

      // Play Screen (3 players * 30s = 1:30)
      expect(find.text('1:30'), findsOneWidget);
      expect(find.text(ImpostorStrings.proceedToDiscussion), findsOneWidget);

      await tester.ensureVisible(
        find.text(ImpostorStrings.proceedToDiscussion),
      );
      await tester.tap(find.text(ImpostorStrings.proceedToDiscussion));
      await tester.pumpAndSettle();

      // Discussion Screen (no 5-minute option)
      expect(find.text(ImpostorStrings.roundTitle(1)), findsOneWidget);
      expect(find.text(ImpostorStrings.timerMinutesOption(1)), findsOneWidget);
      expect(find.text(ImpostorStrings.timerMinutesOption(2)), findsOneWidget);
      expect(find.text(ImpostorStrings.timerMinutesOption(3)), findsOneWidget);
      expect(find.text(ImpostorStrings.timerMinutesOption(5)), findsNothing);

      await tester.ensureVisible(find.text(ImpostorStrings.proceedToVoting));
      await tester.tap(find.text(ImpostorStrings.proceedToVoting));
      await tester.pumpAndSettle();

      // Voting Screen Round 1: test Skip Vote button first
      expect(find.text(ImpostorStrings.skipVoteButton), findsOneWidget);
      await tester.ensureVisible(find.text(ImpostorStrings.skipVoteButton));
      await tester.tap(find.text(ImpostorStrings.skipVoteButton));
      await tester.pumpAndSettle();

      // Confirm Skip Vote dialog -> advances to Round 2 Play Screen
      expect(find.text(ImpostorStrings.confirmSkipVoteTitle), findsOneWidget);
      await tester.tap(find.text(ImpostorStrings.confirmSkipVoteButton));
      await tester.pumpAndSettle();

      // Round 2 Play Screen (all 3 players still alive -> 1:30)
      expect(find.text(ImpostorStrings.roundTitle(2)), findsOneWidget);
      expect(find.text('1:30'), findsOneWidget);
      await tester.ensureVisible(
        find.text(ImpostorStrings.proceedToDiscussion),
      );
      await tester.tap(find.text(ImpostorStrings.proceedToDiscussion));
      await tester.pumpAndSettle();

      // Round 2 Discussion Screen -> proceed to Voting
      expect(find.text(ImpostorStrings.roundTitle(2)), findsOneWidget);
      await tester.ensureVisible(find.text(ImpostorStrings.proceedToVoting));
      await tester.tap(find.text(ImpostorStrings.proceedToVoting));
      await tester.pumpAndSettle();

      // Voting Screen: select the Impostor -> remaining alive are Civilian & Mr. White (2 players, 0 Impostor) -> Mr. White wins!
      final impostor = gameController.state.players.firstWhere(
        (p) => p.role == Role.impostor,
      );

      await tester.tap(find.text(impostor.name));
      await tester.pumpAndSettle();

      final eliminateBtnText = ImpostorStrings.eliminatePlayerButton(
        impostor.name,
      );
      await tester.ensureVisible(find.text(eliminateBtnText));
      await tester.tap(find.text(eliminateBtnText));
      await tester.pumpAndSettle();

      // Confirm elimination dialog
      await tester.tap(find.text(ImpostorStrings.confirmEliminateButton));
      await tester.pumpAndSettle();

      // Elimination Screen reveals role
      expect(
        find.text(ImpostorStrings.playerEliminatedHeadline(impostor.name)),
        findsOneWidget,
      );
      expect(find.text(ImpostorStrings.seeFinalResult), findsOneWidget);

      await tester.tap(find.text(ImpostorStrings.seeFinalResult));
      await tester.pumpAndSettle();

      // Result Screen shows Mr. White Wins & button to proceed to challenge
      expect(find.text(ImpostorStrings.mrWhiteWinsTitle), findsOneWidget);
      expect(find.text(ImpostorStrings.proceedToChallenge), findsOneWidget);

      await tester.ensureVisible(find.text(ImpostorStrings.proceedToChallenge));
      await tester.tap(find.text(ImpostorStrings.proceedToChallenge));
      await tester.pumpAndSettle();

      // Challenge ToD Screen: 2 losers (Civilian + Impostor) each draw 1 card
      expect(find.text(TodStrings.chooseCardPrompt), findsOneWidget);

      // Loser 1 picks Truth (blue card)
      await tester.ensureVisible(
        find.bySemanticsLabel(TodStrings.pickTruthSemanticLabel),
      );
      await tester.tap(
        find.bySemanticsLabel(TodStrings.pickTruthSemanticLabel),
      );
      await tester.pumpAndSettle();

      expect(find.text(TodStrings.nextLoserButton), findsOneWidget);
      await tester.ensureVisible(find.text(TodStrings.nextLoserButton));
      await tester.tap(find.text(TodStrings.nextLoserButton));
      await tester.pumpAndSettle();

      // Loser 2 picks Dare (purple card)
      await tester.ensureVisible(
        find.bySemanticsLabel(TodStrings.pickDareSemanticLabel),
      );
      await tester.tap(find.bySemanticsLabel(TodStrings.pickDareSemanticLabel));
      await tester.pumpAndSettle();

      expect(find.text(TodStrings.finishChallengesButton), findsOneWidget);
      await tester.ensureVisible(find.text(TodStrings.finishChallengesButton));
      await tester.tap(find.text(TodStrings.finishChallengesButton));
      await tester.pumpAndSettle();

      expect(find.text(TodStrings.allChallengesDoneTitle), findsOneWidget);
      expect(find.text(ImpostorStrings.playAgainSamePlayers), findsOneWidget);
    },
  );
}
