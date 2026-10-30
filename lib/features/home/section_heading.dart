import 'package:flutter/material.dart';

import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Text(
      text.toUpperCase(),
      style: ClayText.label.copyWith(color: c.ink.withValues(alpha: 0.75)),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Text(text, style: ClayText.title.copyWith(color: c.ink));
  }
}
