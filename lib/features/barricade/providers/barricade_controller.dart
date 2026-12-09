import 'package:flutter/foundation.dart';

import '../../../core/services/app_audio_service.dart';
import '../logic/barricade_logic.dart';
import '../models/barricade_models.dart';

class BarricadeController extends ChangeNotifier {
  BarricadeController();

  /// Instance bersama agar halaman Setup, Gameplay, dan Result tetap terhubung
  /// tanpa perlu memodifikasi file di luar `lib/features/barricade/`.
  static final BarricadeController instance = BarricadeController();

  int _playerCount = 2;
  final List<String> _playerNames = [
    'Player 1',
    'Player 2',
    'Player 3',
    'Player 4',
  ];
  bool _challengesEnabled = false;
  BarricadePunishmentType _punishmentType = BarricadePunishmentType.tod;

  List<BarricadePlayer> _players = const [];
  final List<BarricadeWall> _walls = [];
  int _currentTurnIndex = 0;
  BarricadeActionMode _actionMode = BarricadeActionMode.movePawn;
  BarricadeOrientation _wallOrientation = BarricadeOrientation.horizontal;
  bool _pawnSelected = true;
  BarricadeWall? _previewWall;
  WallValidationResult? _previewValidation;
  int? _winnerIndex;

  // --- Getters Setup ---
  int get playerCount => _playerCount;
  bool get challengesEnabled => _challengesEnabled;
  BarricadePunishmentType get punishmentType => _punishmentType;

  List<String> get activePlayerNames =>
      List<String>.unmodifiable(_playerNames.take(_playerCount));

  /// Mengembalikan himpunan indeks pemain aktif yang memiliki nama kembar.
  Set<int> get duplicateNameIndexes {
    final seen = <String, int>{};
    final duplicates = <int>{};
    for (var i = 0; i < _playerCount; i++) {
      final normalized = _effectiveName(i).toLowerCase();
      if (seen.containsKey(normalized)) {
        duplicates.add(seen[normalized]!);
        duplicates.add(i);
      } else {
        seen[normalized] = i;
      }
    }
    return duplicates;
  }

  // --- Getters Gameplay ---
  List<BarricadePlayer> get players =>
      List<BarricadePlayer>.unmodifiable(_players);
  List<BarricadeWall> get walls => List<BarricadeWall>.unmodifiable(_walls);
  int get currentTurnIndex => _currentTurnIndex;
  BarricadePlayer get currentPlayer => _players[_currentTurnIndex];
  BarricadeActionMode get actionMode => _actionMode;
  BarricadeOrientation get wallOrientation => _wallOrientation;
  bool get pawnSelected => _pawnSelected;
  BarricadeWall? get previewWall => _previewWall;
  WallValidationResult? get previewValidation => _previewValidation;
  int? get winnerIndex => _winnerIndex;
  bool get isGameOver => _winnerIndex != null;

  BarricadePlayer? get winner =>
      _winnerIndex != null && _winnerIndex! < _players.length
          ? _players[_winnerIndex!]
          : null;

  /// Seluruh pemain selain pemenang menjadi penerima hukuman di akhir permainan.
  List<BarricadePlayer> get losingPlayers {
    if (_winnerIndex == null) return const [];
    return _players
        .where((player) => player.index != _winnerIndex)
        .toList(growable: false);
  }

  /// Petak-petak valid yang dapat dituju oleh pion pemain aktif saat ini.
  List<GridCoord> get validPawnMoves {
    if (_players.isEmpty ||
        isGameOver ||
        _actionMode != BarricadeActionMode.movePawn ||
        !_pawnSelected) {
      return const [];
    }
    return BarricadeLogic.getValidPawnMoves(
      playerIndex: _currentTurnIndex,
      players: _players,
      walls: _walls,
    );
  }

  bool get canConfirmWallPlacement =>
      _actionMode == BarricadeActionMode.placeWall &&
      _previewWall != null &&
      (_previewValidation?.isValid ?? false);

  String _effectiveName(int index) {
    final raw = _playerNames[index].trim();
    return raw.isEmpty ? 'Player ${index + 1}' : raw;
  }

  /// Orientasi default batang barikade mengikuti posisi sisi pemain:
  /// - Atas (Biru) & Bawah (Oranye): Horizontal
  /// - Kiri (Hijau) & Kanan (Merah): Vertikal
  BarricadeOrientation _defaultWallOrientationForPlayer(int playerIndex) {
    final side = BarricadePlayer.sideOf(playerIndex);
    return (side == BarricadeSide.left || side == BarricadeSide.right)
        ? BarricadeOrientation.vertical
        : BarricadeOrientation.horizontal;
  }

  // --- Mutators Setup ---
  void setPlayerCount(int count) {
    if (count < 2 || count > 4) return;
    if (_playerCount == count) return;
    _playerCount = count;
    notifyListeners();
  }

  void updatePlayerName(int index, String name) {
    if (index < 0 || index >= _playerNames.length) return;
    _playerNames[index] = name;
    notifyListeners();
  }

  void setChallengesEnabled(bool enabled) {
    if (_challengesEnabled == enabled) return;
    _challengesEnabled = enabled;
    notifyListeners();
  }

  void setPunishmentType(BarricadePunishmentType type) {
    if (_punishmentType == type) return;
    _punishmentType = type;
    notifyListeners();
  }

  /// Mereset opsi halaman Setup ke nilai default (2 pemain, tantangan OFF).
  void resetSetupDefaults() {
    _playerCount = 2;
    for (var i = 0; i < _playerNames.length; i++) {
      _playerNames[i] = 'Player ${i + 1}';
    }
    _challengesEnabled = false;
    _punishmentType = BarricadePunishmentType.tod;
    _winnerIndex = null;
    _previewWall = null;
    _previewValidation = null;
    notifyListeners();
  }

  // --- Mutators Gameplay ---
  /// Memulai pertandingan baru berdasarkan pengaturan di halaman Setup.
  void startGame() {
    _players = List<BarricadePlayer>.generate(_playerCount, (index) {
      final startCoord = BarricadePlayer.sideStarts[index];
      return BarricadePlayer(
        index: index,
        name: _effectiveName(index),
        position: startCoord,
        startPosition: startCoord,
      );
    });
    _walls.clear();
    _currentTurnIndex = 0;
    _actionMode = BarricadeActionMode.movePawn;
    _wallOrientation = _defaultWallOrientationForPlayer(0);
    _pawnSelected = true;
    _previewWall = null;
    _previewValidation = null;
    _winnerIndex = null;
    AppAudioService.instance.playSfx(SfxType.gameStart);
    notifyListeners();
  }

  /// Toggle mode pasang garis saat pemain aktif mengetuk batang barikade di panel sisinya sendiri.
  /// Ketuk sekali untuk masuk mode pasang garis, ketuk lagi untuk batal & kembali ke gerak pion.
  void togglePlaceWallFromPanel(int tappedPlayerIndex) {
    if (isGameOver || _players.isEmpty) return;
    if (tappedPlayerIndex != _currentTurnIndex) return;

    if (_actionMode == BarricadeActionMode.placeWall) {
      setActionMode(BarricadeActionMode.movePawn);
    } else {
      if (currentPlayer.wallsRemaining <= 0) return;
      _wallOrientation = _defaultWallOrientationForPlayer(_currentTurnIndex);
      setActionMode(BarricadeActionMode.placeWall);
    }
  }

  /// Mengatur mode aksi pada giliran aktif (gerak pion vs pasang garis).
  void setActionMode(BarricadeActionMode mode) {
    if (isGameOver) return;
    if (mode == BarricadeActionMode.placeWall &&
        currentPlayer.wallsRemaining <= 0) {
      return;
    }
    _actionMode = mode;
    if (mode == BarricadeActionMode.movePawn) {
      _pawnSelected = true;
      _previewWall = null;
      _previewValidation = null;
    } else {
      _pawnSelected = false;
    }
    notifyListeners();
  }

  /// Mengubah orientasi pemasangan garis (Horizontal / Vertikal) dan memvalidasi ulang pratinjau.
  void setWallOrientation(BarricadeOrientation orientation) {
    if (isGameOver) return;
    _wallOrientation = orientation;
    if (_actionMode != BarricadeActionMode.placeWall &&
        currentPlayer.wallsRemaining > 0) {
      _actionMode = BarricadeActionMode.placeWall;
      _pawnSelected = false;
    }
    if (_previewWall != null) {
      final r = _previewWall!.anchorRow;
      final c = _previewWall!.anchorCol;
      _previewWall = null;
      selectWallPreview(r, c);
      return;
    }
    notifyListeners();
  }

  void toggleWallOrientation() {
    setWallOrientation(
      _wallOrientation == BarricadeOrientation.horizontal
          ? BarricadeOrientation.vertical
          : BarricadeOrientation.horizontal,
    );
  }

  /// Menangani klik pada petak papan `(row, col)`.
  /// - Jika mengeklik pion milik sendiri: kembali ke mode gerak pion & sorot langkah valid.
  /// - Jika mengeklik petak sorotan valid: langsung pindahkan pion & cek kemenangan di `(4, 4)` (`FINISH`).
  bool onCellTapped(int row, int col) {
    if (isGameOver || _players.isEmpty) return false;
    final tapped = GridCoord(row, col);

    if (tapped == currentPlayer.position) {
      _actionMode = BarricadeActionMode.movePawn;
      _pawnSelected = true;
      _previewWall = null;
      _previewValidation = null;
      AppAudioService.instance.playSfx(SfxType.tap);
      notifyListeners();
      return false;
    }

    if (_actionMode != BarricadeActionMode.movePawn || !_pawnSelected) {
      return false;
    }

    final validMoves = validPawnMoves;
    if (!validMoves.contains(tapped)) return false;

    final updatedPlayer = currentPlayer.copyWith(position: tapped);
    _players = List<BarricadePlayer>.of(_players)
      ..[_currentTurnIndex] = updatedPlayer;

    if (tapped == BarricadeLogic.finishCoord) {
      _winnerIndex = _currentTurnIndex;
      _previewWall = null;
      _previewValidation = null;
      AppAudioService.instance.playSfx(SfxType.victory);
      notifyListeners();
      return true;
    }

    AppAudioService.instance.playSfx(SfxType.move);
    _advanceTurn();
    return true;
  }

  /// Memilih titik sela grid `(anchorRow, anchorCol)` (`0..7`) untuk pratinjau pemasangan garis.
  /// Jika pemain mengetuk pratinjau garis hijau (valid) yang sama sekali lagi, langsung pasang garis tersebut!
  void selectWallPreview(int anchorRow, int anchorCol) {
    if (isGameOver || _players.isEmpty) return;
    final clampedRow = anchorRow.clamp(0, 7);
    final clampedCol = anchorCol.clamp(0, 7);

    // Jika mengetuk pratinjau garis hijau yang sama untuk kedua kalinya -> langsung konfirmasi pasang!
    if (_actionMode == BarricadeActionMode.placeWall &&
        _previewWall != null &&
        _previewWall!.anchorRow == clampedRow &&
        _previewWall!.anchorCol == clampedCol &&
        _previewWall!.orientation == _wallOrientation &&
        (_previewValidation?.isValid ?? false)) {
      confirmWallPlacement();
      return;
    }

    _actionMode = BarricadeActionMode.placeWall;
    _pawnSelected = false;

    final candidate = BarricadeWall(
      anchorRow: clampedRow,
      anchorCol: clampedCol,
      orientation: _wallOrientation,
      ownerIndex: _currentTurnIndex,
    );

    _previewWall = candidate;
    _previewValidation = BarricadeLogic.validateWallPlacement(
      candidate: candidate,
      players: _players,
      existingWalls: _walls,
      currentPlayerWallsRemaining: currentPlayer.wallsRemaining,
    );
    AppAudioService.instance.playSfx(
      (_previewValidation?.isValid ?? false) ? SfxType.tick : SfxType.error,
    );
    notifyListeners();
  }

  void clearWallPreview() {
    if (_previewWall == null && _previewValidation == null) return;
    _previewWall = null;
    _previewValidation = null;
    notifyListeners();
  }

  /// Mengonfirmasi pemasangan garis pada posisi pratinjau yang sudah divalidasi BFS.
  bool confirmWallPlacement() {
    if (!canConfirmWallPlacement || _previewWall == null) return false;

    _walls.add(_previewWall!);
    final updatedPlayer = currentPlayer.copyWith(
      wallsRemaining: currentPlayer.wallsRemaining - 1,
    );
    _players = List<BarricadePlayer>.of(_players)
      ..[_currentTurnIndex] = updatedPlayer;

    AppAudioService.instance.playSfx(SfxType.wall);
    _advanceTurn();
    return true;
  }

  void _advanceTurn() {
    _currentTurnIndex = (_currentTurnIndex + 1) % _players.length;
    _actionMode = BarricadeActionMode.movePawn;
    _wallOrientation = _defaultWallOrientationForPlayer(_currentTurnIndex);
    _pawnSelected = true;
    _previewWall = null;
    _previewValidation = null;
    notifyListeners();
  }
}
