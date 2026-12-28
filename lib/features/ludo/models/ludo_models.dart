import 'package:flutter/foundation.dart';

import '../../../core/strings/ludo_strings.dart';
import '../../impostor/widgets/challenge_selector.dart';

/// Empat warna standar Ludo searah jarum jam: Merah, Hijau, Kuning, Biru.
enum LudoColor {
  red(
    symbolPrefix: 'M',
    trackOffset: 0,
  ),
  green(
    symbolPrefix: 'H',
    trackOffset: 13,
  ),
  yellow(
    symbolPrefix: 'K',
    trackOffset: 26,
  ),
  blue(
    symbolPrefix: 'B',
    trackOffset: 39,
  );

  const LudoColor({
    required this.symbolPrefix,
    required this.trackOffset,
  });

  final String symbolPrefix;
  final int trackOffset;

  String get label {
    switch (this) {
      case LudoColor.red:
        return LudoStrings.colorRed;
      case LudoColor.green:
        return LudoStrings.colorGreen;
      case LudoColor.yellow:
        return LudoStrings.colorYellow;
      case LudoColor.blue:
        return LudoStrings.colorBlue;
    }
  }

  String get displayInitial => label.substring(0, 1).toUpperCase();
}

/// Pilihan pasangan warna berseberangan untuk mode 2 pemain.
enum TwoPlayerColorPair {
  redYellow([LudoColor.red, LudoColor.yellow]),
  greenBlue([LudoColor.green, LudoColor.blue]);

  const TwoPlayerColorPair(this.colors);

  final List<LudoColor> colors;
}

/// Fase giliran permainan Ludo.
enum LudoPhase {
  roll('ROLL'),
  selectToken('SELECT_TOKEN'),
  animating('ANIMATING'),
  gameOver('GAME_OVER');

  const LudoPhase(this.code);

  final String code;
}

@immutable
class LudoPlayer {
  const LudoPlayer({
    required this.id,
    required this.name,
    required this.color,
  });

  final String id;
  final String name;
  final LudoColor color;

  LudoPlayer copyWith({
    String? id,
    String? name,
    LudoColor? color,
  }) {
    return LudoPlayer(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LudoPlayer &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          color == other.color;

  @override
  int get hashCode => Object.hash(id, name, color);
}

@immutable
class LudoToken {
  const LudoToken({
    required this.id,
    required this.playerId,
    required this.color,
    required this.index,
    this.position = 0,
  });

  /// ID unik bidak, misal: 'M1', 'M2', 'H1', 'K1', 'B1'.
  final String id;
  final String playerId;
  final LudoColor color;

  /// Nomor urut bidak (1..4).
  final int index;

  /// Posisi relatif bidak:
  /// - 0: di kandang (yard)
  /// - 1: petak start warna sendiri
  /// - 1..51: jalur bersama (shared track)
  /// - 52..56: lajur akhir (home column)
  /// - 57: finish
  final int position;

  bool get isInYard => position == 0;
  bool get isOnTrack => position >= 1 && position <= 51;
  bool get isInHomeColumn => position >= 52 && position <= 56;
  bool get isFinished => position == 57;

  /// Posisi absolut di jalur bersama (0..51), atau `null` jika di kandang,
  /// lajur akhir, atau finish.
  int? get absolutePosition {
    if (!isOnTrack) return null;
    return (color.trackOffset + position - 1) % 52;
  }

  LudoToken copyWith({
    String? id,
    String? playerId,
    LudoColor? color,
    int? index,
    int? position,
  }) {
    return LudoToken(
      id: id ?? this.id,
      playerId: playerId ?? this.playerId,
      color: color ?? this.color,
      index: index ?? this.index,
      position: position ?? this.position,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LudoToken &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          playerId == other.playerId &&
          color == other.color &&
          index == other.index &&
          position == other.position;

  @override
  int get hashCode => Object.hash(id, playerId, color, index, position);
}

@immutable
class LudoGameState {
  const LudoGameState({
    required this.players,
    required this.tokens,
    this.currentPlayerIndex = 0,
    this.diceValue,
    this.lastDiceValue = 1,
    this.consecutiveSixes = 0,
    this.phase = LudoPhase.roll,
    this.finishOrder = const <String>[],
    this.challengesEnabled = false,
    this.challengeType = ChallengeType.tod,
    this.rollId = 0,
    this.movingTokenId,
    this.lastStatusMessage,
    this.diceRolledInCurrentStep = false,
  });

  final List<LudoPlayer> players;
  final List<LudoToken> tokens;
  final int currentPlayerIndex;
  final int? diceValue;

  /// Nilai dadu terakhir yang pernah keluar agar dadu di giliran berikutnya
  /// tetap menampilkan angka terakhir (tidak otomatis kembali ke 1).
  final int lastDiceValue;

  final int consecutiveSixes;
  final LudoPhase phase;

  /// Urutan `player.id` yang sudah menyelesaikan 4 bidaknya ke posisi 57.
  final List<String> finishOrder;

  /// Opsi setup: apakah tantangan hukuman untuk peringkat terakhir aktif.
  final bool challengesEnabled;

  /// Jenis tantangan hukuman yang dipilih pada halaman Setup.
  final ChallengeType challengeType;

  /// Nomor urut lemparan dadu untuk menyingkronkan animasi putaran 3D.
  final int rollId;

  /// ID bidak yang sedang menjalani animasi perpindahan kotak-ke-kotak.
  final String? movingTokenId;

  /// Pesan status singkat pada giliran terakhir (mis. "Tidak ada langkah").
  final String? lastStatusMessage;

  /// Penanda internal bahwa `applyDiceRoll` sudah memperbarui `consecutiveSixes`
  /// pada langkah ini.
  final bool diceRolledInCurrentStep;

  LudoPlayer get currentPlayer => players[currentPlayerIndex];

  List<LudoToken> tokensOfPlayer(String playerId) =>
      tokens.where((t) => t.playerId == playerId).toList(growable: false);

  List<LudoToken> tokensOfColor(LudoColor color) =>
      tokens.where((t) => t.color == color).toList(growable: false);

  int yardCount(String playerId) =>
      tokens.where((t) => t.playerId == playerId && t.isInYard).length;

  int trackCount(String playerId) => tokens
      .where(
        (t) => t.playerId == playerId && (t.isOnTrack || t.isInHomeColumn),
      )
      .length;

  int finishCount(String playerId) =>
      tokens.where((t) => t.playerId == playerId && t.isFinished).length;

  bool isPlayerFinished(String playerId) =>
      finishOrder.contains(playerId) || finishCount(playerId) == 4;

  LudoGameState copyWith({
    List<LudoPlayer>? players,
    List<LudoToken>? tokens,
    int? currentPlayerIndex,
    int? diceValue,
    bool clearDiceValue = false,
    int? lastDiceValue,
    int? consecutiveSixes,
    LudoPhase? phase,
    List<String>? finishOrder,
    bool? challengesEnabled,
    ChallengeType? challengeType,
    int? rollId,
    String? movingTokenId,
    bool clearMovingTokenId = false,
    String? lastStatusMessage,
    bool clearLastStatusMessage = false,
    bool? diceRolledInCurrentStep,
  }) {
    return LudoGameState(
      players: players ?? this.players,
      tokens: tokens ?? this.tokens,
      currentPlayerIndex: currentPlayerIndex ?? this.currentPlayerIndex,
      diceValue: clearDiceValue ? null : (diceValue ?? this.diceValue),
      lastDiceValue: lastDiceValue ?? this.lastDiceValue,
      consecutiveSixes: consecutiveSixes ?? this.consecutiveSixes,
      phase: phase ?? this.phase,
      finishOrder: finishOrder ?? this.finishOrder,
      challengesEnabled: challengesEnabled ?? this.challengesEnabled,
      challengeType: challengeType ?? this.challengeType,
      rollId: rollId ?? this.rollId,
      movingTokenId:
          clearMovingTokenId ? null : (movingTokenId ?? this.movingTokenId),
      lastStatusMessage: clearLastStatusMessage
          ? null
          : (lastStatusMessage ?? this.lastStatusMessage),
      diceRolledInCurrentStep:
          diceRolledInCurrentStep ?? this.diceRolledInCurrentStep,
    );
  }
}

