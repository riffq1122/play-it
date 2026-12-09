import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/services/app_audio_service.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';

class DiscussionTimer extends StatefulWidget {
  const DiscussionTimer({super.key});

  @override
  State<DiscussionTimer> createState() => _DiscussionTimerState();
}

class _DiscussionTimerState extends State<DiscussionTimer> {
  static const List<int> _minuteOptions = [1, 2, 3];

  int _selectedMinutes = 2;
  int _remainingSeconds = 120;
  bool _isRunning = false;
  bool _hasFinished = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _selectDuration(int minutes) {
    _timer?.cancel();
    setState(() {
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
      _isRunning = false;
      _hasFinished = false;
    });
  }

  void _toggleStartPause() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }

    if (_remainingSeconds <= 0) {
      _remainingSeconds = _selectedMinutes * 60;
    }

    setState(() {
      _isRunning = true;
      _hasFinished = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_remainingSeconds <= 1) {
        timer.cancel();
        AppAudioService.instance.playSfx(SfxType.alert);
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
          _hasFinished = true;
        });
      } else {
        final next = _remainingSeconds - 1;
        if (next <= 5) {
          AppAudioService.instance.playSfx(SfxType.tick);
        }
        setState(() => _remainingSeconds = next);
      }
    });
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = _selectedMinutes * 60;
      _isRunning = false;
      _hasFinished = false;
    });
  }

  String _formatTime(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClaySurface(
      color: c.surface,
      radius: ClayRadius.md,
      padding: const EdgeInsets.all(ClaySpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.timer_rounded,
                  size: 20,
                  color: c.ink,
                ),
              ),
              const SizedBox(width: ClaySpace.s8),
              Expanded(
                child: Text(
                  ImpostorStrings.timerHeader,
                  style: ClayText.cardTitleSm.copyWith(color: c.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: ClaySpace.s12),
          Wrap(
            spacing: ClaySpace.s8,
            runSpacing: ClaySpace.s8,
            children: _minuteOptions.map((mins) {
              final selected = _selectedMinutes == mins;
              return Semantics(
                selected: selected,
                child: ClayPressable(
                  onTap: () => _selectDuration(mins),
                  semanticLabel: ImpostorStrings.timerMinutesOption(mins),
                  builder: (context, pressed) => ClaySurface(
                    color: selected ? ClayColors.primary : c.well,
                    shadowColor: selected ? ClayColors.amberDeep : null,
                    radius: ClayRadius.pill,
                    pressed: pressed,
                    padding: const EdgeInsets.symmetric(
                      horizontal: ClaySpace.s14,
                      vertical: ClaySpace.s10,
                    ),
                    child: Text(
                      ImpostorStrings.timerMinutesOption(mins),
                      style: ClayText.badge.copyWith(
                        color: selected ? ClayColors.navy : c.ink,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: ClaySpace.s14),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s16,
              vertical: ClaySpace.s12,
            ),
            decoration: BoxDecoration(
              color: _hasFinished ? ClayColors.coralLight : c.well,
              borderRadius: BorderRadius.circular(ClayRadius.md),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatTime(_remainingSeconds),
                  style: ClayText.headline.copyWith(color: c.ink),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ClayPressable(
                      onTap: _toggleStartPause,
                      semanticLabel: _isRunning
                          ? ImpostorStrings.timerPause
                          : ImpostorStrings.timerStart,
                      builder: (context, pressed) => ClaySurface(
                        color: ClayColors.primary,
                        shadowColor: ClayColors.amberDeep,
                        radius: ClayRadius.sm,
                        pressed: pressed,
                        padding: const EdgeInsets.symmetric(
                          horizontal: ClaySpace.s14,
                          vertical: ClaySpace.s10,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ExcludeSemantics(
                              child: Icon(
                                _isRunning
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: 18,
                                color: ClayColors.navy,
                              ),
                            ),
                            const SizedBox(width: ClaySpace.s4),
                            Text(
                              _isRunning
                                  ? ImpostorStrings.timerPause
                                  : ImpostorStrings.timerStart,
                              style: ClayText.button.copyWith(
                                color: ClayColors.navy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: ClaySpace.s8),
                    ClayPressable(
                      onTap: _reset,
                      semanticLabel: ImpostorStrings.timerReset,
                      builder: (context, pressed) => ClaySurface(
                        color: ClayColors.white,
                        radius: ClayRadius.sm,
                        pressed: pressed,
                        width: ClaySize.minTouch,
                        height: ClaySize.minTouch,
                        child: Center(
                          child: ExcludeSemantics(
                            child: Icon(
                              Icons.refresh_rounded,
                              size: 20,
                              color: c.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_hasFinished) ...[
            const SizedBox(height: ClaySpace.s10),
            Semantics(
              container: true,
              liveRegion: true,
              child: Text(
                ImpostorStrings.timerFinishedAnnouncement,
                style: ClayText.caption.copyWith(color: c.ink),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
