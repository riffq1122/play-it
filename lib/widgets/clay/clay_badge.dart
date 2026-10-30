import 'package:flutter/material.dart';

import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import 'clay_surface.dart';

class ClayBadge extends StatelessWidget {
  const ClayBadge({
    super.key,
    required this.text,
    required this.backgroundColor,
    required this.textColor,
    this.leading,
    this.excludeSemantics = false,
  });

  final String text;
  final Color backgroundColor;
  final Color textColor;
  final Widget? leading;
  final bool excludeSemantics;

  @override
  Widget build(BuildContext context) {
    Widget badge = ClaySurface(
      color: backgroundColor,
      radius: ClayRadius.pill,
      padding: const EdgeInsets.symmetric(
        horizontal: ClaySpace.s12,
        vertical: ClaySpace.s4,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (leading != null) ...[
              leading!,
              const SizedBox(width: ClaySpace.s8),
            ],
            Text(text, style: ClayText.badge.copyWith(color: textColor)),
          ],
        ),
      ),
    );

    if (excludeSemantics) {
      return ExcludeSemantics(child: badge);
    }

    return badge;
  }
}
