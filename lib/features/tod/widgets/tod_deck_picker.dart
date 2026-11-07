import 'package:flutter/material.dart';

import '../../../core/strings/tod_strings.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../models/tod_card.dart';
import 'tod_playing_card.dart';

class TodDeckPicker extends StatelessWidget {
  const TodDeckPicker({
    super.key,
    required this.onPick,
  });

  final ValueChanged<TodType> onPick;

  @override
  Widget build(BuildContext context) {
    final c = TodCardPalette.truth;
    final d = TodCardPalette.dare;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          TodStrings.chooseCardPrompt,
          style: ClayText.caption,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: ClaySpace.s16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _DeckOption(
                type: TodType.truth,
                badgeText: TodStrings.truthLabel,
                hintText: TodStrings.truthCardHint,
                semanticLabel: TodStrings.pickTruthSemanticLabel,
                accentColor: c.darkAccent,
                badgeSurface: c.coverOuter,
                onTap: () => onPick(TodType.truth),
              ),
            ),
            const SizedBox(width: ClaySpace.s14),
            Expanded(
              child: _DeckOption(
                type: TodType.dare,
                badgeText: TodStrings.dareLabel,
                hintText: TodStrings.dareCardHint,
                semanticLabel: TodStrings.pickDareSemanticLabel,
                accentColor: d.darkAccent,
                badgeSurface: d.coverOuter,
                onTap: () => onPick(TodType.dare),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DeckOption extends StatelessWidget {
  const _DeckOption({
    required this.type,
    required this.badgeText,
    required this.hintText,
    required this.semanticLabel,
    required this.accentColor,
    required this.badgeSurface,
    required this.onTap,
  });

  final TodType type;
  final String badgeText;
  final String hintText;
  final String semanticLabel;
  final Color accentColor;
  final Color badgeSurface;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClayPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      builder: (context, pressed) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TodCardCover(type: type, pressed: pressed),
            const SizedBox(height: ClaySpace.s10),
            ExcludeSemantics(
              child: ClayBadge(
                text: badgeText,
                backgroundColor: badgeSurface.withValues(alpha: 0.22),
                textColor: accentColor,
              ),
            ),
            const SizedBox(height: ClaySpace.s4),
            ExcludeSemantics(
              child: Text(
                hintText,
                style: ClayText.caption.copyWith(color: accentColor),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        );
      },
    );
  }
}
