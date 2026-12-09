import 'package:flutter/foundation.dart';

@immutable
class WordPair {
  const WordPair({
    required this.first,
    required this.second,
    this.isCustom = false,
  });

  final String first;
  final String second;
  final bool isCustom;

  Map<String, dynamic> toJson() => {
    'first': first,
    'second': second,
    'isCustom': isCustom,
  };

  factory WordPair.fromJson(Map<String, dynamic> json) {
    return WordPair(
      first: (json['first'] as String? ?? '').trim(),
      second: (json['second'] as String? ?? '').trim(),
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }

  static String _normalize(String text) =>
      text.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

  bool matchesPair(String a, String b) {
    final na = _normalize(a);
    final nb = _normalize(b);
    final nFirst = _normalize(first);
    final nSecond = _normalize(second);
    return (na == nFirst && nb == nSecond) || (na == nSecond && nb == nFirst);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WordPair && matchesPair(other.first, other.second);
  }

  @override
  int get hashCode {
    final list = [_normalize(first), _normalize(second)]..sort();
    return Object.hash(list[0], list[1]);
  }
}
