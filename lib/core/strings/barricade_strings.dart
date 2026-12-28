import 'app_locale.dart';

abstract final class BarricadeStrings {
  static String _t(String id, String en) => AppLocale.tr(id, en);

  // Setup Screen
  static String get setupSubtitle => _t(
    'Balapan ke petak FINISH sambil memasang barikade',
    'Race to the FINISH tile while placing barricades',
  );
  static String playerCountOption(int count) =>
      _t('$count Pemain', '$count Players');
  static String selectPlayerCountSemantic(String label) =>
      _t('Pilih $label', 'Select $label');

  // Gameplay Wall Controls & Validation
  static String get rotateWallSemantic =>
      _t('Putar orientasi garis', 'Rotate barricade orientation');
  static String get rotateWallButton => _t('Putar', 'Rotate');
  static String get placeWallSemantic =>
      _t('Pasang garis sekarang', 'Place barricade now');
  static String get placeWallButton => _t('Pasang', 'Place');
  static String get cancelWallSemantic =>
      _t('Batal pasang garis', 'Cancel placing barricade');
  static String get cancelWallButton => _t('Batal', 'Cancel');
  static String get wallsLeftLabel => _t('Garis Sisa', 'Walls Left');

  static String get errorOutOfWalls => _t(
    'Stok garis barikade kamu sudah habis!',
    'You have no barricade walls left!',
  );
  static String get errorOutOfBounds => _t(
    'Posisi garis keluar dari batas papan!',
    'Barricade placement is outside the board!',
  );
  static String get errorWallConflict => _t(
    'Garis tidak boleh menumpuk atau menyilang garis lain!',
    'Barricades cannot overlap or cross another wall!',
  );
  static String get errorPathBlocked => _t(
    'Jalur ke FINISH tidak boleh tertutup total!',
    'Path to FINISH cannot be completely blocked!',
  );

  // Result Screen
  static String playerWinsTitle(String name) =>
      _t('$name Menang!', '$name Wins!');
  static String get winnerHeroSubtitle => _t(
    'Juara 1 - Pion pertama yang berhasil mencapai petak FINISH (4, 4).',
    '1st Place - First pawn to reach the FINISH tile (4, 4).',
  );
  static String get allPlayersResultLabel =>
      _t('Hasil semua pemain', 'All players results');
  static String punishmentRecipientsLabel(String names) =>
      _t('Penerima hukuman: $names', 'Penalty recipients: $names');
  static String get startPunishmentButton =>
      _t('Mulai Hukuman', 'Start Penalty');
  static String get playAgainButton => _t('Main Lagi', 'Play Again');
  static String get winnerTileSubtitle => _t(
    'Juara 1 - Mencapai petak FINISH',
    '1st Place - Reached the FINISH tile',
  );
  static String loserTileSubtitle(int remaining, int max) => _t(
    'Kalah - Garis Sisa $remaining/$max',
    'Lost - Walls Left $remaining/$max',
  );
  static String get rankFirstBadge => _t('Juara 1', '1st Place');
  static String get punishmentBadge => _t('Hukuman', 'Penalty');

  // Guide Drawer
  static String get howToPlaySectionTitle =>
      _t('Cara Bermain:', 'How to Play:');
  static String get rulesSectionTitle =>
      _t('Aturan Permainan:', 'Game Rules:');

  static String get howToPlayStep1 => _t(
    'Setiap pemain memulai dari titik tengah sisinya di papan 9x9 dengan 1 pion berwarna dan stok 7 garis barikade (7/7).',
    'Each player starts at the center of their edge on the 9x9 board with 1 colored pawn and 7 barricade walls (7/7).',
  );
  static String get howToPlayStep2 => _t(
    'Pada gilirannya, ketuk petak sorotan di sekitar pion untuk melangkah, atau ketuk batang barikade di panel sisimu untuk memasang garis penghalang sepanjang 2 petak.',
    'On your turn, tap a highlighted tile around your pawn to move, or tap the barricade bar on your player panel to place a 2-tile wall.',
  );
  static String get howToPlayStep3 => _t(
    'Jika pion berhadapan langsung dengan pion lawan dan petak tepat di belakang lawan tidak terhalang garis, pion boleh melompati pion lawan tersebut.',
    'If your pawn faces an opponent pawn directly and the tile behind them is not blocked by a wall, you can jump right over them.',
  );

  static List<String> get howToPlaySteps => [
    howToPlayStep1,
    howToPlayStep2,
    howToPlayStep3,
  ];

  static String get ruleItem1 => _t(
    'Pemain pertama yang pionnya berhasil mendarat tepat di petak FINISH (4, 4) di pusat papan langsung keluar sebagai pemenang.',
    'The first player to land their pawn directly on the center FINISH tile (4, 4) immediately wins the game.',
  );
  static String get ruleItem2 => _t(
    'Garis barikade tidak boleh keluar batas papan, menumpuk, menyilang garis lain, atau menutup total seluruh jalur pemain mana pun menuju petak FINISH.',
    'Barricade walls cannot go out of bounds, overlap, cross other walls, or completely block any player from reaching FINISH.',
  );
  static String get ruleItem3 => _t(
    'Seluruh pemain selain pemenang wajib menjalani 1 giliran tantangan hukuman di akhir permainan apabila fitur tantangan diaktifkan di awal.',
    'All non-winning players must complete 1 penalty challenge turn at the end of the match if challenges were enabled.',
  );

  static List<String> get ruleItems => [
    ruleItem1,
    ruleItem2,
    ruleItem3,
  ];

  static List<String> get allCurrent => [
    setupSubtitle,
    rotateWallSemantic,
    rotateWallButton,
    placeWallSemantic,
    placeWallButton,
    cancelWallSemantic,
    cancelWallButton,
    wallsLeftLabel,
    errorOutOfWalls,
    errorOutOfBounds,
    errorWallConflict,
    errorPathBlocked,
    winnerHeroSubtitle,
    allPlayersResultLabel,
    startPunishmentButton,
    playAgainButton,
    winnerTileSubtitle,
    rankFirstBadge,
    punishmentBadge,
    howToPlaySectionTitle,
    rulesSectionTitle,
    howToPlayStep1,
    howToPlayStep2,
    howToPlayStep3,
    ruleItem1,
    ruleItem2,
    ruleItem3,
  ];
}
