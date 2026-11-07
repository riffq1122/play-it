import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/clay_colors.dart';
import '../../theme/clay_tokens.dart';

class ClaySwitch extends StatelessWidget {
  const ClaySwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  static const double _trackWidth = 52.0;
  static const double _trackHeight = 32.0;
  static const double _thumbSize = 24.0;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final duration = disableAnimations
        ? Duration.zero
        : ClayDurations.pressUp;

    final trackColor = value ? ClayColors.primary : c.well;
    final thumbColor = value ? ClayColors.navy : c.secondaryText;

    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onChanged!(!value);
              },
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: ClaySize.minTouch,
            minHeight: ClaySize.minTouch,
          ),
          child: Center(
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
              width: _trackWidth,
              height: _trackHeight,
              padding: const EdgeInsets.all(ClaySpace.s4),
              decoration: BoxDecoration(
                color: trackColor,
                borderRadius: BorderRadius.circular(ClayRadius.pill),
              ),
              child: AnimatedAlign(
                duration: duration,
                curve: Curves.easeOutCubic,
                alignment: value
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: AnimatedContainer(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  width: _thumbSize,
                  height: _thumbSize,
                  decoration: BoxDecoration(
                    color: thumbColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

