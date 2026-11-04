import 'package:flutter/foundation.dart';

import 'role.dart';

@immutable
class GameSettings {
  const GameSettings({
    required this.playerNames,
    this.challengesEnabled = false,
    this.challengeType = ChallengeType.spinWheel,
  });

  final List<String> playerNames;
  final bool challengesEnabled;
  final ChallengeType challengeType;

  GameSettings copyWith({
    List<String>? playerNames,
    bool? challengesEnabled,
    ChallengeType? challengeType,
  }) {
    return GameSettings(
      playerNames: playerNames ?? this.playerNames,
      challengesEnabled: challengesEnabled ?? this.challengesEnabled,
      challengeType: challengeType ?? this.challengeType,
    );
  }
}
