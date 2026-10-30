import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/strings/app_strings.dart';

void main() {
  group('No Emoji Enforcement Test', () {
    // Regex matching unicode emojis, pictographs, and bullet symbols like ●
    final emojiRegex = RegExp(
      r'[\u{1F300}-\u{1F9FF}'
      r'\u{1FA00}-\u{1FAFF}'
      r'\u{2600}-\u{26FF}'
      r'\u{2700}-\u{27BF}'
      r'\u{1F600}-\u{1F64F}'
      r'\u{1F680}-\u{1F6FF}'
      r'\u{1F1E0}-\u{1F1FF}'
      r'\u{25CF}' // Black circle bullet
      r']',
      unicode: true,
    );

    test(
      'All centralized strings in AppStrings must not contain any emoji',
      () {
        for (final text in AppStrings.all) {
          expect(
            emojiRegex.hasMatch(text),
            isFalse,
            reason: 'String "$text" contains an emoji or forbidden symbol!',
          );
        }
      },
    );

    testWidgets(
      'Rendered HomeScreen contains no emoji or forbidden bullet in any Text widget',
      (tester) async {
        await tester.pumpWidget(const PlayItApp());
        await tester.pumpAndSettle();

        final textWidgets = tester.widgetList<Text>(find.byType(Text));
        expect(textWidgets.isNotEmpty, isTrue);

        for (final widget in textWidgets) {
          final content = widget.data ?? widget.textSpan?.toPlainText() ?? '';
          expect(
            emojiRegex.hasMatch(content),
            isFalse,
            reason: 'Rendered Text widget contains emoji: "$content"',
          );
        }
      },
    );
  });
}
