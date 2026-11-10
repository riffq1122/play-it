import 'package:flutter/foundation.dart';

import '../../../core/strings/tod_strings.dart';

enum TodType {
  truth,
  dare,
}

enum TodDifficulty {
  easy,
  medium,
  hard;

  String get label {
    switch (this) {
      case TodDifficulty.easy:
        return TodStrings.difficultyEasy;
      case TodDifficulty.medium:
        return TodStrings.difficultyMedium;
      case TodDifficulty.hard:
        return TodStrings.difficultyHard;
    }
  }

  String get packTitle {
    switch (this) {
      case TodDifficulty.easy:
        return TodStrings.packEasyTitle;
      case TodDifficulty.medium:
        return TodStrings.packMediumTitle;
      case TodDifficulty.hard:
        return TodStrings.packHardTitle;
    }
  }
}

@immutable
class TodPrompt {
  const TodPrompt({
    required this.type,
    required this.text,
    this.difficulty = TodDifficulty.medium,
    this.isCustom = false,
  });

  final TodType type;
  final String text;
  final TodDifficulty difficulty;
  final bool isCustom;

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'text': text,
    'difficulty': difficulty.name,
    'isCustom': isCustom,
  };

  factory TodPrompt.fromJson(Map<String, dynamic> json) {
    final rawType = json['type'] as String? ?? 'truth';
    final parsedType = rawType == TodType.dare.name
        ? TodType.dare
        : TodType.truth;
    final rawDiff = json['difficulty'] as String?;
    final parsedDiff = rawDiff != null
        ? TodDifficulty.values.firstWhere(
            (d) => d.name == rawDiff,
            orElse: () => TodDifficulty.medium,
          )
        : TodDifficulty.medium;
    return TodPrompt(
      type: parsedType,
      text: (json['text'] as String? ?? '').trim(),
      difficulty: parsedDiff,
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }

  static String _normalize(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TodPrompt &&
        other.type == type &&
        _normalize(other.text) == _normalize(text);
  }

  @override
  int get hashCode => Object.hash(type, _normalize(text));
}
