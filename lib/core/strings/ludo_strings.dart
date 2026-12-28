import 'app_locale.dart';

abstract final class LudoStrings {
  static String _t(String id, String en) => AppLocale.tr(id, en);

  // General & Navigation
  static const title = 'Ludo';
  static String get setupSubtitle => _t(
    'Atur pemain, warna, dan aturan permainan',
    'Set up players, colors, and game options',
  );
  static String get resultTitle => _t('Hasil Akhir Ludo', 'Ludo Final Results');
  static String get gameMenuTooltip =>
      _t('Buka panduan dan aturan', 'Open guide and rules');

  // Color names
  static String get colorRed => _t('Merah', 'Red');
  static String get colorGreen => _t('Hijau', 'Green');
  static String get colorYellow => _t('Kuning', 'Yellow');
  static String get colorBlue => _t('Biru', 'Blue');

  // Setup Screen
  static String get playerCountLabel =>
      _t('Jumlah pemain', 'Number of players');
  static String get colorPairLabel => _t(
    'Pilihan warna (2 pemain berseberangan)',
    'Color pair (2 opposite corners)',
  );
  static String get pairRedYellow => _t('Merah - Kuning', 'Red - Yellow');
  static String get pairGreenBlue => _t('Hijau - Biru', 'Green - Blue');
  static String get pairRedYellowSemantic => _t(
    'Pilih pasangan warna Merah dan Kuning',
    'Select Red and Yellow color pair',
  );
  static String get pairGreenBlueSemantic => _t(
    'Pilih pasangan warna Hijau dan Biru',
    'Select Green and Blue color pair',
  );
  static String get playerNamesLabel =>
      _t('Nama dan warna pemain', 'Player names and colors');
  static String get startGameButton => _t('Mulai Permainan', 'Start Game');

  // Validation Messages
  static String get nameRequiredError =>
      _t('Nama wajib diisi (1-12 karakter)', 'Name is required (1-12 chars)');
  static String get nameTooLongError =>
      _t('Nama maksimal 12 karakter', 'Name can be at most 12 characters');
  static String get duplicateNameError =>
      _t('Nama pemain tidak boleh kembar', 'Player names must be unique');

  // Game Screen
  static String get rollDiceButton => _t('Lempar Dadu', 'Roll Dice');
  static String get noValidMovesMessage => _t('Tidak ada langkah', 'No valid moves');
  static String get threeSixesMessage => _t(
    'Tiga angka 6 berturut-turut! Giliran dibatalkan',
    'Three 6s in a row! Turn forfeited',
  );
  static String get bonusRollMessage => _t('Lemparan bonus!', 'Bonus roll!');

  // Dialogs (Pause / Exit)
  static String get pauseDialogTitle => _t('Permainan Dijeda', 'Game Paused');
  static String get pauseDialogSubtitle => _t(
    'Pilih tindakan untuk melanjutkan',
    'Choose an option to continue',
  );
  static String get resumeGameButton =>
      _t('Lanjutkan Permainan', 'Resume Game');
  static String get exitToSetupButton =>
      _t('Kembali ke Setup', 'Back to Setup');

  // Result Screen
  static String get championBannerSubtitle => _t(
    'Berhasil memasukkan semua 4 bidak ke petak finish!',
    'Successfully brought all 4 tokens home to finish!',
  );
  static String get standingsSectionLabel =>
      _t('Peringkat pemain', 'Player standings');
  static String get punishmentSectionTitle => _t('Hukuman', 'Penalty');
  static String get punishmentSubtitle => _t(
    'Hukuman untuk pemain peringkat terakhir',
    'Penalty for the last-place player',
  );
  static String get punishmentLastPlaceBadge =>
      _t('Peringkat terakhir', 'Last place');
  static String get playAgainButton => _t('Main Lagi', 'Play Again');
  static String get backToSetupButton =>
      _t('Kembali ke Setup', 'Back to Setup');

  // Guide & Rules Drawer
  static String get guideHeaderTitle => _t('Panduan Ludo', 'Ludo Guide');
  static String get closeGuideTooltip => _t('Tutup panduan', 'Close guide');
  static String get howToPlayTab => _t('Cara Main', 'How to Play');
  static String get rulesTab => _t('Aturan', 'Rules');
  static String get howToPlayTabSemanticLabel =>
      _t('Tab Cara Main', 'How to Play Tab');
  static String get rulesTabSemanticLabel => _t('Tab Aturan', 'Rules Tab');

  static String get howToPlayStep1 => _t(
    'Setiap pemain memiliki 4 bidak di kandang dan bergerak searah jarum jam menuju petak finish di tengah.',
    'Each player starts with 4 tokens in their yard and moves clockwise toward the center finish.',
  );
  static String get howToPlayStep2 => _t(
    'Tekan Lempar Dadu pada giliranmu. Angka 6 diperlukan untuk mengeluarkan bidak dari kandang ke petak start.',
    'Tap Roll Dice on your turn. Roll a 6 to bring a token out of your yard onto the start tile.',
  );
  static String get howToPlayStep3 => _t(
    'Pilih salah satu bidak yang menyala untuk maju sesuai angka dadu. Jika hanya ada 1 langkah valid, bidak bergerak otomatis.',
    'Tap a glowing token to advance by the dice value. If only 1 valid move exists, it moves automatically.',
  );
  static String get howToPlayStep4 => _t(
    'Dapatkan lemparan bonus setiap kali mendapat angka 6, menangkap bidak lawan, atau memasukkan bidak ke finish.',
    'Earn a bonus roll whenever you roll a 6, capture an opponent token, or reach the finish tile.',
  );
  static String get howToPlayStep5 => _t(
    'Pemain pertama yang memasukkan keempat bidaknya ke petak finish (posisi 57) menjadi Juara 1.',
    'The first player to bring all 4 tokens into the finish tile (position 57) wins 1st Place.',
  );

  static List<String> get howToPlaySteps => [
    howToPlayStep1,
    howToPlayStep2,
    howToPlayStep3,
    howToPlayStep4,
    howToPlayStep5,
  ];

  static String get ruleItem1 => _t(
    'Keluar kandang: Bidak hanya bisa keluar ke petak start (posisi 1) jika dadu menunjukkan angka 6.',
    'Leaving the yard: A token can only enter its start tile (position 1) on a roll of 6.',
  );
  static String get ruleItem2 => _t(
    'Tiga 6 berturut-turut: Lemparan ke-3 dengan angka 6 dibatalkan, bidak tidak bergerak, dan giliran langsung berpindah.',
    'Three consecutive 6s: Rolling a third 6 in a row cancels that roll and immediately ends your turn.',
  );
  static String get ruleItem3 => _t(
    'Menangkap lawan: Mendarat di petak lawan akan mengembalikan bidak lawan ke kandang dan memberi lemparan bonus.',
    'Capturing opponents: Landing on an opponent sends their token back to their yard and grants a bonus roll.',
  );
  static String get ruleItem4 => _t(
    'Petak aman: 4 petak start dan 4 petak bintang adalah petak aman. Bidak di petak aman tidak bisa ditangkap.',
    'Safe tiles: All 4 start tiles and 4 star tiles are safe zones where tokens cannot be captured.',
  );
  static String get ruleItem5 => _t(
    'Blokade: 2 atau lebih bidak sewarna di satu petak membentuk blokade yang tidak bisa ditangkap dan tidak bisa dilewati lawan.',
    'Blockade: 2 or more same-colored tokens on a tile form a blockade that opponents cannot capture or pass.',
  );
  static String get ruleItem6 => _t(
    'Finish tepat: Bidak harus mencapai posisi 57 dengan angka dadu tepat. Bidak di lajur akhir (52-56) aman dari lawan.',
    'Exact finish: Tokens must reach position 57 by exact dice count. Home column tiles (52-56) are safe from opponents.',
  );

  static List<String> get ruleItems => [
    ruleItem1,
    ruleItem2,
    ruleItem3,
    ruleItem4,
    ruleItem5,
    ruleItem6,
  ];

  // Dynamic Format Helpers
  static String playerCountOption(int count) =>
      _t('$count Pemain', '$count Players');
  static String playerCountSemantic(int count) =>
      _t('Pilih $count pemain', 'Select $count players');
  static String defaultPlayerName(int number) =>
      _t('Pemain $number', 'Player $number');
  static bool isDefaultPlayerName(String value, int number) {
    final trimmed = value.trim();
    return trimmed == 'Pemain $number' || trimmed == 'Player $number';
  }

  static String playerNameFieldLabel(int number, String colorName) =>
      _t('Pemain $number ($colorName)', 'Player $number ($colorName)');
  static String tokenSummary(int yard, int track, int finish) => _t(
    'Kandang: $yard | Jalur: $track | Finish: $finish',
    'Yard: $yard | Track: $track | Finish: $finish',
  );
  static String diceResultLabel(int? value) => value == null
      ? _t('Dadu siap', 'Dice ready')
      : _t('Dadu: $value', 'Dice: $value');
  static String tokenSemanticLabel(String colorLabel) => _t(
    'Bidak ${colorLabel.toLowerCase()}',
    '$colorLabel token',
  );

  static String championTitle(String name) =>
      _t('Juara 1: $name', '1st Place: $name');
  static String rankLabel(int rank) =>
      _t('Juara $rank', 'Rank #$rank');
  static String punishmentRecipientLabel(String name) =>
      _t('Penerima hukuman: $name', 'Penalty recipient: $name');

  static List<String> get allCurrent => [
    title,
    setupSubtitle,
    resultTitle,
    gameMenuTooltip,
    colorRed,
    colorGreen,
    colorYellow,
    colorBlue,
    playerCountLabel,
    colorPairLabel,
    pairRedYellow,
    pairGreenBlue,
    pairRedYellowSemantic,
    pairGreenBlueSemantic,
    playerNamesLabel,
    startGameButton,
    nameRequiredError,
    nameTooLongError,
    duplicateNameError,
    rollDiceButton,
    noValidMovesMessage,
    threeSixesMessage,
    bonusRollMessage,
    pauseDialogTitle,
    pauseDialogSubtitle,
    resumeGameButton,
    exitToSetupButton,
    championBannerSubtitle,
    standingsSectionLabel,
    punishmentSectionTitle,
    punishmentSubtitle,
    punishmentLastPlaceBadge,
    playAgainButton,
    backToSetupButton,
    guideHeaderTitle,
    closeGuideTooltip,
    howToPlayTab,
    rulesTab,
    howToPlayTabSemanticLabel,
    rulesTabSemanticLabel,
    howToPlayStep1,
    howToPlayStep2,
    howToPlayStep3,
    howToPlayStep4,
    howToPlayStep5,
    ruleItem1,
    ruleItem2,
    ruleItem3,
    ruleItem4,
    ruleItem5,
    ruleItem6,
  ];

  static List<String> get all => allCurrent;
}
