import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../providers/impostor_game_controller.dart';
import '../widgets/discussion_timer.dart';
import '../widgets/impostor_scaffold.dart';

class DiscussionScreen extends StatelessWidget {
  const DiscussionScreen({super.key});

  void _goToVoting(BuildContext context) {
    context.read<ImpostorGameController>().startVoting();
    Navigator.of(context).pushReplacementNamed(AppRoutes.impostorVoting);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ImpostorGameController>().state;

    return ImpostorScaffold(
      title: ImpostorStrings.roundTitle(state.round),
      subtitle: ImpostorStrings.playerCountValue(state.alivePlayers.length),
      confirmExitOnBack: true,
      children: [
        // 1. Timer diskusi
        const EntranceAnimation(
          index: 0,
          child: DiscussionTimer(),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 2. Tombol lanjut ke voting
        EntranceAnimation(
          index: 1,
          child: ClayButton(
            label: ImpostorStrings.proceedToVoting,
            icon: Icons.how_to_vote_rounded,
            onTap: () => _goToVoting(context),
          ),
        ),
      ],
    );
  }
}
