abstract final class LudoStrings {
  // General & Navigation
  static const title = 'Ludo';
  static const setupSubtitle = 'Atur pemain, warna, dan aturan permainan';
  static const resultTitle = 'Hasil Akhir Ludo';
  static const gameMenuTooltip = 'Buka panduan dan aturan';

  // Setup Screen
  static const playerCountLabel = 'Jumlah pemain';
  static const colorPairLabel = 'Pilihan warna (2 pemain berseberangan)';
  static const pairRedYellow = 'Merah - Kuning';
  static const pairGreenBlue = 'Hijau - Biru';
  static const pairRedYellowSemantic = 'Pilih pasangan warna Merah dan Kuning';
  static const pairGreenBlueSemantic = 'Pilih pasangan warna Hijau dan Biru';
  static const playerNamesLabel = 'Nama dan warna pemain';
  static const startGameButton = 'Mulai Permainan';

  // Validation Messages
  static const nameRequiredError = 'Nama wajib diisi (1-12 karakter)';
  static const nameTooLongError = 'Nama maksimal 12 karakter';
  static const duplicateNameError = 'Nama pemain tidak boleh kembar';

  // Game Screen
  static const rollDiceButton = 'Lempar Dadu';
  static const noValidMovesMessage = 'Tidak ada langkah';
  static const threeSixesMessage =
      'Tiga angka 6 berturut-turut! Giliran dibatalkan';
  static const bonusRollMessage = 'Lemparan bonus!';

  // Dialogs (Pause / Exit)
  static const pauseDialogTitle = 'Permainan Dijeda';
  static const pauseDialogSubtitle = 'Pilih tindakan untuk melanjutkan';
  static const resumeGameButton = 'Lanjutkan Permainan';
  static const exitToSetupButton = 'Kembali ke Setup';

  // Result Screen
  static const championBannerSubtitle =
      'Berhasil memasukkan semua 4 bidak ke petak finish!';
  static const standingsSectionLabel = 'Peringkat pemain';
  static const punishmentSectionTitle = 'Hukuman';
  static const punishmentSubtitle = 'Hukuman untuk pemain peringkat terakhir';
  static const punishmentLastPlaceBadge = 'Peringkat terakhir';
  static const playAgainButton = 'Main Lagi';
  static const backToSetupButton = 'Kembali ke Setup';

  // Guide & Rules Drawer
  static const guideHeaderTitle = 'Panduan Ludo';
  static const closeGuideTooltip = 'Tutup panduan';
  static const howToPlayTab = 'Cara Main';
  static const rulesTab = 'Aturan';
  static const howToPlayTabSemanticLabel = 'Tab Cara Main';
  static const rulesTabSemanticLabel = 'Tab Aturan';

  static const howToPlayStep1 =
      'Setiap pemain memiliki 4 bidak di kandang dan bergerak searah jarum jam menuju petak finish di tengah.';
  static const howToPlayStep2 =
      'Tekan Lempar Dadu pada giliranmu. Angka 6 diperlukan untuk mengeluarkan bidak dari kandang ke petak start.';
  static const howToPlayStep3 =
      'Pilih salah satu bidak yang menyala untuk maju sesuai angka dadu. Jika hanya ada 1 langkah valid, bidak bergerak otomatis.';
  static const howToPlayStep4 =
      'Dapatkan lemparan bonus setiap kali mendapat angka 6, menangkap bidak lawan, atau memasukkan bidak ke finish.';
  static const howToPlayStep5 =
      'Pemain pertama yang memasukkan keempat bidaknya ke petak finish (posisi 57) menjadi Juara 1.';

  static const List<String> howToPlaySteps = [
    howToPlayStep1,
    howToPlayStep2,
    howToPlayStep3,
    howToPlayStep4,
    howToPlayStep5,
  ];

  static const ruleItem1 =
      'Keluar kandang: Bidak hanya bisa keluar ke petak start (posisi 1) jika dadu menunjukkan angka 6.';
  static const ruleItem2 =
      'Tiga 6 berturut-turut: Lemparan ke-3 dengan angka 6 dibatalkan, bidak tidak bergerak, dan giliran langsung berpindah.';
  static const ruleItem3 =
      'Menangkap lawan: Mendarat di petak lawan akan mengembalikan bidak lawan ke kandang dan memberi lemparan bonus.';
  static const ruleItem4 =
      'Petak aman: 4 petak start dan 4 petak bintang adalah petak aman. Bidak di petak aman tidak bisa ditangkap.';
  static const ruleItem5 =
      'Blokade: 2 atau lebih bidak sewarna di satu petak membentuk blokade yang tidak bisa ditangkap dan tidak bisa dilewati lawan.';
  static const ruleItem6 =
      'Finish tepat: Bidak harus mencapai posisi 57 dengan angka dadu tepat. Bidak di lajur akhir (52-56) aman dari lawan.';

  static const List<String> ruleItems = [
    ruleItem1,
    ruleItem2,
    ruleItem3,
    ruleItem4,
    ruleItem5,
    ruleItem6,
  ];

  // Dynamic Format Helpers
  static String playerCountOption(int count) => '$count Pemain';
  static String playerCountSemantic(int count) => 'Pilih $count pemain';
  static String defaultPlayerName(int number) => 'Pemain $number';
  static String playerNameFieldLabel(int number, String colorName) =>
      'Pemain $number ($colorName)';
  static String tokenSummary(int yard, int track, int finish) =>
      'Kandang: $yard | Jalur: $track | Finish: $finish';
  static String diceResultLabel(int? value) =>
      value == null ? 'Dadu siap' : 'Dadu: $value';

  static String championTitle(String name) => 'Juara 1: $name';
  static String rankLabel(int rank) => 'Juara $rank';
  static String punishmentRecipientLabel(String name) =>
      'Penerima hukuman: $name';

  /// Semua string statis untuk pengujian bebas emoji
  static const List<String> all = [
    title,
    setupSubtitle,
    resultTitle,
    gameMenuTooltip,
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
}

