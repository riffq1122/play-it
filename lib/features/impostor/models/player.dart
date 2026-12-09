import 'package:flutter/foundation.dart';

import 'role.dart';

@immutable
class Player {
  const Player({
    required this.id,
    required this.name,
    required this.role,
    required this.word,
    this.isAlive = true,
  });

  final int id;
  final String name;
  final Role role;
  final String? word;
  final bool isAlive;

  Player copyWith({
    int? id,
    String? name,
    Role? role,
    String? word,
    bool clearWord = false,
    bool? isAlive,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      word: clearWord ? null : (word ?? this.word),
      isAlive: isAlive ?? this.isAlive,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Player &&
        other.id == id &&
        other.name == name &&
        other.role == role &&
        other.word == word &&
        other.isAlive == isAlive;
  }

  @override
  int get hashCode => Object.hash(id, name, role, word, isAlive);
}
