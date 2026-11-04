import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../providers/impostor_game_controller.dart';
import '../widgets/discussion_timer.dart';
import '../widgets/impostor_scaffold.dart';

class DiscussionScreen extends StatelessWidget {
  const DiscussionScreen({super.key});

  static const List<String> _discussionPoints = [
    ImpostorStrings.discussionPoint1,
    ImpostorStrings.discussionPoint2,
    ImpostorStrings.discussionPoint3,
    ImpostorStrings.discussionPoint4,
    ImpostorStrings.discussionPoint5,
  ];

  void _goToVoting(BuildContext context) {
    context.read<ImpostorGameController>().startVoting();
    Navigator.of(context).pushReplacementNamed(AppRoutes.impostorVoting);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final state = context.watch<ImpostorGameController>().state;
    final clueOrder = state.clueOrder;

    return ImpostorScaffold(
      title: ImpostorStrings.roundTitle(state.round),
      subtitle: ImpostorStrings.playerCountValue(state.alivePlayers.length),
      confirmExitOnBack: true,
      children: [
        // 1. Urutan sebut petunjuk
        EntranceAnimation(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(ImpostorStrings.clueOrderHeader),
              const SizedBox(height: ClaySpace.s10),
              ClaySurface(
                color: ClayColors.skyLight,
                gradient: ClayColors.ludoGradient,
                shadowColor: ClayColors.skyDeep,
                radius: ClayRadius.md,
                padding: const EdgeInsets.all(ClaySpace.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ImpostorStrings.clueRuleText,
                      style: ClayText.caption.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: ClaySpace.s12),
                    Wrap(
                      spacing: ClaySpace.s8,
                      runSpacing: ClaySpace.s8,
                      children: [
                        for (var i = 0; i < clueOrder.length; i++)
                          ClaySurface(
                            color: ClayColors.white,
                            radius: ClayRadius.pill,
                            padding: const EdgeInsets.symmetric(
                              horizontal: ClaySpace.s12,
                              vertical: ClaySpace.s8,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: ClayColors.players[
                                        clueOrder[i].id %
                                            ClayColors.players.length],
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '${i + 1}',
                                    style: ClayText.badge.copyWith(
                                      color: (clueOrder[i].id %
                                                      ClayColors
                                                          .players.length ==
                                                  0 ||
                                              clueOrder[i].id %
                                                      ClayColors
                                                          .players.length ==
                                                  1)
                                          ? ClayColors.navy
                                          : ClayColors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: ClaySpace.s8),
                                Text(
                                  clueOrder[i].name,
                                  style: ClayText.badge.copyWith(color: c.ink),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 2. Panduan hal yang perlu didiskusikan
        EntranceAnimation(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(ImpostorStrings.discussionGuideHeader),
              const SizedBox(height: ClaySpace.s10),
              ClaySurface(
                color: ClayColors.violetLight,
                gradient: ClayColors.todGradient,
                shadowColor: ClayColors.violetDeep,
                radius: ClayRadius.md,
                padding: const EdgeInsets.all(ClaySpace.s16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < _discussionPoints.length; i++) ...[
                      if (i > 0) const SizedBox(height: ClaySpace.s10),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ExcludeSemantics(
                            child: ClaySphere(
                              diameter: 28,
                              color: ClayColors.white,
                              icon: Icons.forum_rounded,
                              iconColor: c.ink,
                              iconSize: 14,
                            ),
                          ),
                          const SizedBox(width: ClaySpace.s10),
                          Expanded(
                            child: Text(
                              _discussionPoints[i],
                              style: ClayText.caption.copyWith(color: c.ink),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 3. Timer opsional
        const EntranceAnimation(
          index: 2,
          child: DiscussionTimer(),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 4. Tombol lanjut ke voting
        EntranceAnimation(
          index: 3,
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
