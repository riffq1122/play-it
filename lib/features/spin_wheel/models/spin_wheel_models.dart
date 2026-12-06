import 'package:flutter/foundation.dart';

enum SpinWheelSource { preset, custom }

@immutable
class SpinWheelItem {
  const SpinWheelItem({
    required this.id,
    required this.text,
    this.isCustom = false,
  });

  final String id;
  final String text;
  final bool isCustom;

  SpinWheelItem copyWith({
    String? id,
    String? text,
    bool? isCustom,
  }) {
    return SpinWheelItem(
      id: id ?? this.id,
      text: text ?? this.text,
      isCustom: isCustom ?? this.isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'isCustom': isCustom,
  };

  factory SpinWheelItem.fromJson(Map<String, dynamic> json) {
    final rawText = (json['text'] as String? ?? '').trim();
    final rawId = (json['id'] as String? ?? '').trim();
    return SpinWheelItem(
      id: rawId.isNotEmpty ? rawId : rawText.toLowerCase(),
      text: rawText,
      isCustom: json['isCustom'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SpinWheelItem &&
        other.id == id &&
        other.text.toLowerCase() == text.toLowerCase();
  }

  @override
  int get hashCode => Object.hash(id, text.toLowerCase());
}

@immutable
class SpinWheelPreset {
  const SpinWheelPreset({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.items,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<SpinWheelItem> items;
}
