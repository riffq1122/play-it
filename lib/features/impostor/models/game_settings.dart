import 'package:flutter/foundation.dart';

import '../logic/role_distribution.dart';
import '../widgets/challenge_selector.dart';
import 'role.dart';

@immutable
class GameSettings {
  const GameSettings({
    required this.playerNames,
    this.roleMode = RoleMode.auto,
    this.roleCount = const RoleCount(civilian: 2, impostor: 1, mrWhite: 1),
    this.challengesEnabled = false,
    this.challengeType = ChallengeType.tod,
  });

  final List<String> playerNames;
  final RoleMode roleMode;
  final RoleCount roleCount;
  final bool challengesEnabled;
  final ChallengeType challengeType;

  GameSettings copyWith({
    List<String>? playerNames,
    RoleMode? roleMode,
    RoleCount? roleCount,
    bool? challengesEnabled,
    ChallengeType? challengeType,
  }) {
    return GameSettings(
      playerNames: playerNames ?? this.playerNames,
      roleMode: roleMode ?? this.roleMode,
      roleCount: roleCount ?? this.roleCount,
      challengesEnabled: challengesEnabled ?? this.challengesEnabled,
      challengeType: challengeType ?? this.challengeType,
    );
  }
}
