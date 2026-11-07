import 'package:flutter/foundation.dart';

enum TodType {
  truth,
  dare,
}

@immutable
class TodPrompt {
  const TodPrompt({
    required this.type,
    required this.text,
    this.isCustom = false,
  });

  final TodType type;
  final String text;
  final bool isCustom;

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'text': text,
    'isCustom': isCustom,
  };

  factory TodPrompt.fromJson(Map<String, dynamic> json) {
    final rawType = json['type'] as String? ?? 'truth';
    final parsedType = rawType == TodType.dare.name
        ? TodType.dare
        : TodType.truth;
    return TodPrompt(
      type: parsedType,
      text: (json['text'] as String? ?? '').trim(),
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
