abstract final class LudoStrings {
  // General & Setup Header
  static const title = 'Ludo';
  static const setupSubtitle = 'Balapan 4 pion menuju markas tengah';
  static const playerCountLabel = 'Jumlah pemain';
  static const playerNamesLabel = 'Nama pemain';
  static const challengeSectionTitle = 'Tantangan hukuman';
  static const enableChallengeLabel = 'Aktifkan tantangan untuk yang kalah';
  static const enableChallengeSubtitle =
      'Pemain yang kalah wajib menjalani 1 giliran tantangan di akhir game';
  static const selectChallengeTypeLabel = 'Pilih jenis tantangan';
  static const startGame = 'Mulai Game';
  static const duplicateNameError = 'Nama pemain tidak boleh kembar';

  // Player Colors
  static const colorRed = 'Merah';
  static const colorGreen = 'Hijau';
  static const colorYellow = 'Kuning';
  static const colorBlue = 'Biru';

  // Challenge Status Labels
  static const challengeOffLabel = 'Nonaktif';
  static const challengeOnPrefix = 'Aktif';

  // Game Preview Placeholder (before full board gameplay is built)
  static const gameReadyBadge = 'Pengaturan siap';
  static const gamePlaceholderTitle = 'Papan Ludo segera dibangun';
  static const gamePlaceholderSubtitle =
      'Pengaturan pemain dan tantangan sudah tersimpan untuk sesi permainan ini.';
  static const playersSummaryLabel = 'Pemain terdaftar';
  static const challengeSummaryLabel = 'Status tantangan';
  static const backToSetupButton = 'Kembali ke Pengaturan';

  // Guide Drawer
  static const howToPlaySectionTitle = 'Cara Bermain:';
  static const rulesSectionTitle = 'Aturan Permainan:';

  static const List<String> howToPlaySteps = [
    'Pilih 2 hingga 4 pemain beserta nama dan warna markas masing-masing sebelum memulai permainan.',
    'Setiap pemain melempar dadu secara bergiliran untuk mengeluarkan pion dari markas dan melangkah searah jarum jam mengelilingi papan.',
    'Keluar dari markas membutuhkan angka 6 pada dadu, dan angka 6 memberi kesempatan melempar dadu satu kali lagi.',
    'Masukkan keempat pionmu ke petak rumah tengah lebih dulu dari pemain lain untuk keluar sebagai pemenang.',
  ];

  static const List<String> ruleItems = [
    'Mendarat di petak yang ditempati pion lawan (di luar petak aman berbintang) akan memulangkan pion lawan kembali ke markasnya.',
    'Petak berbintang dan petak awal warna merupakan petak aman sehingga pion di sana tidak dapat dipulangkan.',
    'Untuk masuk ke rumah tengah, angka dadu harus pas sesuai sisa langkah pion.',
    'Apabila tantangan hukuman diaktifkan di awal, pemain selain pemenang wajib menjalani 1 giliran tantangan pilihan (Spin Wheel atau Truth or Dare) di akhir permainan.',
  ];

  // Dynamic helpers
  static String playerCountOption(int count) => '$count Pemain';
  static String playerCountSemanticLabel(int count) => 'Pilih $count pemain';
  static String defaultPlayerName(int number) => 'Player $number';
  static String playerNameFieldLabel(int number) => 'Nama pemain $number';

  /// Semua konstanta teks untuk diverifikasi bebas emoji
  static const List<String> all = [
    title,
    setupSubtitle,
    playerCountLabel,
    playerNamesLabel,
    challengeSectionTitle,
    enableChallengeLabel,
    enableChallengeSubtitle,
    selectChallengeTypeLabel,
    startGame,
    duplicateNameError,
    colorRed,
    colorGreen,
    colorYellow,
    colorBlue,
    challengeOffLabel,
    challengeOnPrefix,
    gameReadyBadge,
    gamePlaceholderTitle,
    gamePlaceholderSubtitle,
    playersSummaryLabel,
    challengeSummaryLabel,
    backToSetupButton,
    howToPlaySectionTitle,
    rulesSectionTitle,
    ...howToPlaySteps,
    ...ruleItems,
  ];
}
