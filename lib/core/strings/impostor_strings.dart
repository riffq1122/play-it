abstract final class ImpostorStrings {
  // General & Navigation
  static const title = 'Impostor';
  static const setupSubtitle = 'Temukan penyusup di antara warga';
  static const wordBankTooltip = 'Bank kata';
  static const gameMenuTitle = 'Menu Game';
  static const gameMenuTooltip = 'Buka menu game';
  static const wordBankTitle = 'Bank kata';
  static const wordBankDescription =
      'Kelola pasangan kata rahasia untuk permainan Impostor';
  static const backButtonSemanticLabel = 'Kembali';
  static const exitDialogTitle = 'Keluar dari permainan?';
  static const exitDialogMessage =
      'Progres permainan saat ini akan hilang jika kamu keluar.';
  static const cancel = 'Batal';
  static const exitGame = 'Keluar';

  // Setup Screen
  static const playerCountLabel = 'Jumlah pemain';
  static const playerNamesLabel = 'Nama pemain';
  static const roleDistributionLabel = 'Pembagian peran';
  static const challengeSectionTitle = 'Tantangan hukuman';
  static const enableChallengeLabel = 'Aktifkan tantangan untuk yang kalah';
  static const enableChallengeSubtitle =
      'Pemain yang kalah wajib menjalani 1 giliran tantangan di akhir game';
  static const selectChallengeTypeLabel = 'Pilih jenis tantangan';
  static const startGame = 'Mulai Game';
  static const duplicateNameError = 'Nama pemain tidak boleh kembar';
  static const decreasePlayerSemanticLabel = 'Kurangi jumlah pemain';
  static const increasePlayerSemanticLabel = 'Tambah jumlah pemain';

  // Roles
  static const roleCivilian = 'Civilian';
  static const roleImpostor = 'Impostor';

  // Word Reveal Screen
  static const passPhoneInstruction =
      'Berikan HP ke pemain ini. Pastikan pemain lain tidak mengintip layar.';
  static const tapToRevealPrompt = 'Ketuk tombol di bawah untuk melihat katamu';
  static const secretWordHeader = 'Kata rahasiamu';
  static const rememberWordHint =
      'Ingat kata ini baik-baik, lalu sembunyikan sebelum memberikan HP ke pemain berikutnya.';
  static const showWordButton = 'Lihat Kata';
  static const hideAndNextButton = 'Sembunyikan dan Lanjut';
  static const hideAndStartDiscussionButton = 'Sembunyikan dan Mulai Diskusi';

  // Discussion Screen
  static const clueOrderHeader = 'Urutan sebut petunjuk';
  static const clueRuleText =
      'Tiap pemain menyebut SATU kata petunjuk secara lisan sesuai urutan di bawah. Kata petunjuk tidak boleh sama dengan kata rahasia.';
  static const discussionGuideHeader = 'Yang perlu didiskusikan';
  static const discussionPoint1 =
      'Petunjuk siapa yang terdengar sedikit melenceng dari kelompok?';
  static const discussionPoint2 =
      'Siapa yang ragu-ragu atau memberi petunjuk terlalu umum?';
  static const discussionPoint3 =
      'Siapa yang terkesan hanya mengikuti petunjuk pemain sebelumnya?';
  static const discussionPoint4 =
      'Jangan sebut kata rahasia secara langsung agar penyusup tidak mengetahuinya.';
  static const discussionPoint5 =
      'Sepakati satu pemain yang paling mencurigakan untuk dieliminasi.';
  static const timerHeader = 'Timer diskusi (opsional)';
  static const timerStart = 'Mulai';
  static const timerPause = 'Jeda';
  static const timerReset = 'Ulang';
  static const timerFinishedAnnouncement =
      'Waktu diskusi habis, silakan lanjut ke voting';
  static const proceedToVoting = 'Lanjut ke Voting';

  // Voting Screen
  static const votingTitle = 'Voting Terbuka';
  static const votingSubtitle =
      'Pilih satu pemain yang paling dicurigai berdasarkan hasil diskusi.';
  static const selectPlayerPrompt = 'Pilih pemain untuk dieliminasi';
  static const confirmEliminateTitle = 'Konfirmasi Eliminasi';
  static const confirmEliminateButton = 'Ya, Eliminasi';

  // Elimination Screen
  static const eliminationTitle = 'Hasil Voting';
  static const revealedRoleLabel = 'Peran sebenarnya';
  static const eliminationCivilianMessage =
      'Warga tidak bersalah telah tereliminasi. Penyusup masih bersembunyi di antara kalian!';
  static const eliminationImpostorMessage =
      'Penyusup berhasil tertangkap oleh warga!';
  static const continueNextRound = 'Lanjut ke Ronde Berikutnya';
  static const seeFinalResult = 'Lihat Hasil Akhir';

  // Result Screen
  static const resultTitle = 'Hasil Permainan';
  static const civilianWinsTitle = 'Civilian Menang!';
  static const civilianWinsSubtitle =
      'Penyusup berhasil ditemukan sebelum menguasai permainan.';
  static const impostorWinsTitle = 'Impostor Menang!';
  static const impostorWinsSubtitle =
      'Penyusup berhasil bertahan hingga tersisa 2 pemain terakhir.';
  static const secretWordsSection = 'Kata Rahasia';
  static const civilianWordLabel = 'Kata Civilian';
  static const impostorWordLabel = 'Kata Impostor';
  static const allPlayersRoleSection = 'Peran Semua Pemain';
  static const statusAlive = 'Masih hidup';
  static const statusEliminated = 'Tereliminasi';
  static const challengeLosersHeader = 'Pemain yang Kena Tantangan';
  static const proceedToChallenge = 'Lanjut ke Tantangan';
  static const playAgainSamePlayers = 'Main Lagi (Pemain Sama)';
  static const resetSetup = 'Pengaturan Ulang';

  // Challenge Screens (Spin Wheel & Truth or Dare)
  static const spinWheelChallengeTitle = 'Tantangan Spin Wheel';
  static const todChallengeTitle = 'Tantangan Truth or Dare';
  static const spinButton = 'Putar Roda';
  static const spinningButton = 'Memutar...';
  static const challengeResultHeader = 'Tantanganmu';
  static const chooseTruthOrDarePrompt =
      'Pilih salah satu kartu untuk membuka tantanganmu';
  static const truthLabel = 'Truth';
  static const truthSubtitle = 'Jawab dengan jujur';
  static const dareLabel = 'Dare';
  static const dareSubtitle = 'Lakukan aksi';
  static const nextLoserButton = 'Selesai, Giliran Berikutnya';
  static const finishChallengesButton = 'Selesai Semua Tantangan';

  // Word Bank Screen
  static const addWordPairHeader = 'Tambah pasangan kata baru';
  static const firstWordHint = 'Kata pertama (misal: Kopi)';
  static const secondWordHint = 'Kata kedua (misal: Teh)';
  static const addWordPairButton = 'Tambah Pasangan Kata';
  static const customWordsHeader = 'Kata buatanmu';
  static const emptyCustomWords =
      'Belum ada pasangan kata buatan sendiri. Tambahkan di atas!';
  static const defaultWordsHeader = 'Kata bawaan';
  static const wordValidationEmpty = 'Kedua kata harus diisi';
  static const wordValidationSame = 'Kedua kata tidak boleh sama';
  static const wordValidationTooLong = 'Kata maksimal 24 karakter';
  static const wordValidationDuplicate = 'Pasangan kata ini sudah ada di bank';
  static const wordAddedSuccess = 'Pasangan kata berhasil ditambahkan';
  static const deleteWordConfirmMessage =
      'Apakah Anda yakin ingin menghapus kata ini?';
  static const String deleteWordButton = 'Hapus';

  // Dynamic format helpers
  static String playerCountValue(int count) => '$count pemain';
  static String defaultPlayerName(int number) => 'Player $number';
  static String playerNameFieldLabel(int number) => 'Nama pemain $number';
  static String roleCompositionInfo(int count) {
    final civilians = count - 1;
    return '1 Impostor dan $civilians Civilian';
  }

  static String playerProgress(int current, int total) =>
      'Pemain $current dari $total';
  static String turnOf(String name) => 'Giliran: $name';
  static String roundTitle(int round) => 'Ronde $round';
  static String timerMinutesOption(int minutes) => '$minutes menit';
  static String eliminatePlayerButton(String name) => 'Eliminasi $name';
  static String confirmEliminateMessage(String name) =>
      'Apakah semua sepakat untuk mengeliminasi $name?';
  static String playerEliminatedHeadline(String name) => '$name tereliminasi';
  static String playerWasRole(String name, String role) =>
      '$name adalah $role';
  static String challengeTurnProgress(int current, int total) =>
      'Giliran $current dari $total';
  static String wordCountBadge(int count) => '$count pasang';
  static String deletePairSemanticLabel(String a, String b) =>
      'Hapus pasangan $a dan $b';
  static String selectSuspectSemanticLabel(String name, bool selected) =>
      selected ? '$name, dipilih sebagai tersangka' : 'Pilih $name';

  /// Semua konstanta teks untuk diuji bebas emoji
  static const List<String> all = [
    title,
    setupSubtitle,
    wordBankTooltip,
    gameMenuTitle,
    gameMenuTooltip,
    wordBankTitle,
    wordBankDescription,
    backButtonSemanticLabel,
    exitDialogTitle,
    exitDialogMessage,
    cancel,
    exitGame,
    playerCountLabel,
    playerNamesLabel,
    roleDistributionLabel,
    challengeSectionTitle,
    enableChallengeLabel,
    enableChallengeSubtitle,
    selectChallengeTypeLabel,
    startGame,
    duplicateNameError,
    decreasePlayerSemanticLabel,
    increasePlayerSemanticLabel,
    roleCivilian,
    roleImpostor,
    passPhoneInstruction,
    tapToRevealPrompt,
    secretWordHeader,
    rememberWordHint,
    showWordButton,
    hideAndNextButton,
    hideAndStartDiscussionButton,
    clueOrderHeader,
    clueRuleText,
    discussionGuideHeader,
    discussionPoint1,
    discussionPoint2,
    discussionPoint3,
    discussionPoint4,
    discussionPoint5,
    timerHeader,
    timerStart,
    timerPause,
    timerReset,
    timerFinishedAnnouncement,
    proceedToVoting,
    votingTitle,
    votingSubtitle,
    selectPlayerPrompt,
    confirmEliminateTitle,
    confirmEliminateButton,
    eliminationTitle,
    revealedRoleLabel,
    eliminationCivilianMessage,
    eliminationImpostorMessage,
    continueNextRound,
    seeFinalResult,
    resultTitle,
    civilianWinsTitle,
    civilianWinsSubtitle,
    impostorWinsTitle,
    impostorWinsSubtitle,
    secretWordsSection,
    civilianWordLabel,
    impostorWordLabel,
    allPlayersRoleSection,
    statusAlive,
    statusEliminated,
    challengeLosersHeader,
    proceedToChallenge,
    playAgainSamePlayers,
    resetSetup,
    spinWheelChallengeTitle,
    todChallengeTitle,
    spinButton,
    spinningButton,
    challengeResultHeader,
    chooseTruthOrDarePrompt,
    truthLabel,
    truthSubtitle,
    dareLabel,
    dareSubtitle,
    nextLoserButton,
    finishChallengesButton,
    addWordPairHeader,
    firstWordHint,
    secondWordHint,
    addWordPairButton,
    customWordsHeader,
    emptyCustomWords,
    defaultWordsHeader,
    wordValidationEmpty,
    wordValidationSame,
    wordValidationTooLong,
    wordValidationDuplicate,
    wordAddedSuccess,
    deleteWordConfirmMessage,
    deleteWordButton,
  ];
}
