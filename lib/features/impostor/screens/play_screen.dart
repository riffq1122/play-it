import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../providers/impostor_game_controller.dart';
import '../widgets/impostor_scaffold.dart';

// ignore: constant_identifier_names
const int SECONDS_PER_PLAYER = 30;

class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key});

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  Timer? _timer;
  final ValueNotifier<int> _remainingSeconds = ValueNotifier<int>(0);
  bool _initialized = false;
  bool _hasNavigated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final state = context.read<ImpostorGameController>().state;
      final playerCount = state.alivePlayers.isNotEmpty
          ? state.alivePlayers.length
          : state.players.length;
      _remainingSeconds.value = playerCount * SECONDS_PER_PLAYER;
      _startTimer();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds.value <= 1) {
        timer.cancel();
        _remainingSeconds.value = 0;
        _goToDiscussion();
      } else {
        _remainingSeconds.value -= 1;
      }
    });
  }

  void _goToDiscussion() {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;
    _timer?.cancel();
    _timer = null;
    Navigator.of(context).pushReplacementNamed(AppRoutes.impostorDiscussion);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    _remainingSeconds.dispose();
    super.dispose();
  }

  String _formatTime(int totalSeconds) {
    final mins = totalSeconds ~/ 60;
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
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
        // 1. Timer hitung mundur total
        EntranceAnimation(
          index: 0,
          child: ClaySurface(
            color: ClayColors.skyLight,
            gradient: ClayColors.ludoGradient,
            shadowColor: ClayColors.skyDeep,
            radius: ClayRadius.lg,
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s20,
              vertical: ClaySpace.s20,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.timer_rounded,
                    size: 28,
                    color: c.ink,
                  ),
                ),
                const SizedBox(width: ClaySpace.s10),
                ValueListenableBuilder<int>(
                  valueListenable: _remainingSeconds,
                  builder: (context, seconds, _) {
                    return Text(
                      _formatTime(seconds),
                      style: ClayText.headline.copyWith(color: c.ink),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 2. Daftar urutan sebut petunjuk yang diacak (1, 2, 3, dst. beserta nama pemain)
        EntranceAnimation(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionLabel(ImpostorStrings.clueOrderHeader),
              const SizedBox(height: ClaySpace.s10),
              for (var i = 0; i < clueOrder.length; i++) ...[
                if (i > 0) const SizedBox(height: ClaySpace.s10),
                ClaySurface(
                  color: c.surface,
                  radius: ClayRadius.md,
                  padding: const EdgeInsets.symmetric(
                    horizontal: ClaySpace.s14,
                    vertical: ClaySpace.s12,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: ClayColors.players[
                              clueOrder[i].id % ClayColors.players.length],
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: ClayText.badge.copyWith(
                            color: (clueOrder[i].id %
                                            ClayColors.players.length ==
                                        0 ||
                                    clueOrder[i].id %
                                            ClayColors.players.length ==
                                        1)
                                ? ClayColors.navy
                                : ClayColors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: ClaySpace.s12),
                      Expanded(
                        child: Text(
                          clueOrder[i].name,
                          style: ClayText.cardTitleSm.copyWith(color: c.ink),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 3. Tombol "Lanjut ke Diskusi"
        EntranceAnimation(
          index: 2,
          child: ClayButton(
            label: ImpostorStrings.proceedToDiscussion,
            icon: Icons.forum_rounded,
            onTap: _goToDiscussion,
          ),
        ),
      ],
    );
  }
}

