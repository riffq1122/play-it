import 'package:flutter/foundation.dart';

import '../logic/role_distribution.dart';
import 'role.dart';

@immutable
class GameSettings {
  const GameSettings({
    required this.playerNames,
    this.roleMode = RoleMode.auto,
    this.roleCount = const RoleCount(civilian: 2, impostor: 1, mrWhite: 1),
    this.challengesEnabled = false,
  });

  final List<String> playerNames;
  final RoleMode roleMode;
  final RoleCount roleCount;
  final bool challengesEnabled;

  GameSettings copyWith({
    List<String>? playerNames,
    RoleMode? roleMode,
    RoleCount? roleCount,
    bool? challengesEnabled,
  }) {
    return GameSettings(
      playerNames: playerNames ?? this.playerNames,
      roleMode: roleMode ?? this.roleMode,
      roleCount: roleCount ?? this.roleCount,
      challengesEnabled: challengesEnabled ?? this.challengesEnabled,
    );
  }
}
