import 'app_locale.dart';

abstract final class ImpostorStrings {
  static String _t(String id, String en) => AppLocale.tr(id, en);

  // General & Navigation
  static const title = 'Impostor';
  static String get setupSubtitle => _t(
    'Temukan penyusup di antara warga',
    'Find the impostor hiding among civilians',
  );
  static String get wordBankTooltip => _t('Bank kata', 'Word bank');
  static String get gameMenuTitle => _t('Menu Game', 'Game Menu');
  static String get gameMenuTooltip => _t('Buka menu game', 'Open game menu');
  static String get wordBankTitle => _t('Bank kata', 'Word bank');
  static String get wordBankDescription => _t(
    'Kelola pasangan kata rahasia untuk permainan Impostor',
    'Manage secret word pairs for Impostor',
  );
  static String get backButtonSemanticLabel => _t('Kembali', 'Back');
  static String get exitDialogTitle =>
      _t('Keluar dari permainan?', 'Leave the game?');
  static String get exitDialogMessage => _t(
    'Progres permainan saat ini akan hilang jika kamu keluar.',
    'Current game progress will be lost if you leave.',
  );
  static String get cancel => _t('Batal', 'Cancel');
  static String get exitGame => _t('Keluar', 'Leave');

  // Setup Screen
  static String get playerCountLabel => _t('Jumlah pemain', 'Number of players');
  static String get playerNamesLabel => _t('Nama pemain', 'Player names');
  static String get roleDistributionLabel =>
      _t('Pembagian peran', 'Role distribution');
  static String get wordBankSourceLabel =>
      _t('Sumber bank kata', 'Word bank source');
  static String get wordSourceDefault => _t('Bawaan', 'Default');
  static String get wordSourceCustom => _t('Tambahan', 'Custom Words');
  static String get wordSourceDefaultSemanticLabel =>
      _t('Sumber kata Bawaan', 'Default word source');
  static String get wordSourceCustomSemanticLabel =>
      _t('Sumber kata Tambahan', 'Custom word source');
  static String get emptyCustomWordsSnackbar => _t(
    'Kata tambahan masih kosong. Silakan pilih opsi Tambahan untuk mengisi kata.',
    'Custom words are still empty. Select Custom to add your word pair.',
  );
  static String get challengeSectionTitle =>
      _t('Tantangan hukuman', 'Penalty challenge');
  static String get enableChallengeLabel => _t(
    'Aktifkan tantangan untuk yang kalah',
    'Enable challenge for losing players',
  );
  static String get enableChallengeSubtitle => _t(
    'Pemain yang kalah wajib menjalani 1 giliran tantangan di akhir game',
    'Losing players must complete 1 challenge turn at the end of the game',
  );
  static String get selectChallengeTypeLabel =>
      _t('Pilih jenis tantangan', 'Select challenge type');
  static String get startGame => _t('Mulai Game', 'Start Game');
  static String get duplicateNameError =>
      _t('Nama pemain tidak boleh kembar', 'Player names must be unique');
  static String get decreasePlayerSemanticLabel =>
      _t('Kurangi jumlah pemain', 'Decrease player count');
  static String get increasePlayerSemanticLabel =>
      _t('Tambah jumlah pemain', 'Increase player count');

  // Roles
  static const roleCivilian = 'Civilian';
  static const roleImpostor = 'Impostor';
  static const roleMrWhite = 'Mr. White';

  // Role Distribution Modes & Validation
  static String get modeAuto => _t('Otomatis', 'Auto');
  static String get modeCustom => _t('Kustom', 'Custom');
  static String get modeAutoSemanticLabel => _t('Mode Otomatis', 'Auto Mode');
  static String get modeCustomSemanticLabel => _t('Mode Kustom', 'Custom Mode');
  static String get threePlayersWarning => _t(
    'Mode 3 pemain sangat sulit untuk Civilian.',
    '3-player mode is extra challenging for Civilians.',
  );
  static String get compositionAdjustedSnackbar => _t(
    'Komposisi disesuaikan karena jumlah pemain berubah.',
    'Role composition adjusted due to player count change.',
  );
  static String get riskyCompositionDialogTitle =>
      _t('Komposisi Berisiko', 'Risky Composition');
  static String get changeCompositionButton => _t('Ubah', 'Adjust');
  static String get decreaseImpostorSemanticLabel =>
      _t('Kurangi jumlah Impostor', 'Decrease Impostor count');
  static String get increaseImpostorSemanticLabel =>
      _t('Tambah jumlah Impostor', 'Increase Impostor count');
  static String get decreaseMrWhiteSemanticLabel =>
      _t('Kurangi jumlah Mr. White', 'Decrease Mr. White count');
  static String get increaseMrWhiteSemanticLabel =>
      _t('Tambah jumlah Mr. White', 'Increase Mr. White count');
  static String get autoCalculatedBadge =>
      _t('Dihitung otomatis', 'Auto-calculated');

  // Word Reveal Screen
  static String get passPhoneInstruction => _t(
    'Berikan HP ke pemain ini. Pastikan pemain lain tidak mengintip layar.',
    'Pass the phone to this player. Make sure nobody else peeks at the screen.',
  );
  static String get tapToRevealPrompt => _t(
    'Ketuk tombol di bawah untuk melihat katamu',
    'Tap the button below to reveal your secret word',
  );
  static String get secretWordHeader => _t('Kata rahasiamu', 'Your secret word');
  static String get mrWhiteNoWordMessage => _t(
    'Kamu Mr. White, kamu tidak punya kata.',
    'You are Mr. White, you have no secret word.',
  );
  static String get rememberWordHint => _t(
    'Ingat kata ini baik-baik, lalu sembunyikan sebelum memberikan HP ke pemain berikutnya.',
    'Memorize this word carefully, then hide it before passing the phone to the next player.',
  );
  static String get mrWhiteRememberHint => _t(
    'Berpura-puralah tahu kata rahasia dan dengarkan petunjuk pemain lain dengan saksama.',
    'Pretend you know the secret word and listen closely to everyone else\'s clues.',
  );
  static String get showWordButton => _t('Lihat Kata', 'Reveal Word');
  static String get hideAndNextButton =>
      _t('Sembunyikan dan Lanjut', 'Hide and Next');
  static String get hideAndStartDiscussionButton =>
      _t('Sembunyikan dan Mulai Diskusi', 'Hide and Start Clues');

  // Play & Discussion Screen
  static String get clueOrderHeader =>
      _t('Urutan sebut petunjuk', 'Clue speaking order');
  static String get proceedToDiscussion =>
      _t('Lanjut ke Diskusi', 'Proceed to Discussion');
  static String get timerHeader =>
      _t('Timer diskusi (opsional)', 'Discussion timer (optional)');
  static String get timerStart => _t('Mulai', 'Start');
  static String get timerPause => _t('Jeda', 'Pause');
  static String get timerReset => _t('Ulang', 'Reset');
  static String get timerFinishedAnnouncement => _t(
    'Waktu diskusi habis, silakan lanjut ke voting',
    'Discussion time is up, please proceed to voting',
  );
  static String get proceedToVoting =>
      _t('Lanjut ke Voting', 'Proceed to Voting');

  // Voting Screen
  static String get votingTitle => _t('Voting Terbuka', 'Open Voting');
  static String get votingSubtitle => _t(
    'Pilih satu pemain yang paling dicurigai berdasarkan hasil diskusi.',
    'Vote for the most suspicious player based on your discussion.',
  );
  static String get selectPlayerPrompt =>
      _t('Pilih pemain untuk dieliminasi', 'Select a player to eliminate');
  static String get confirmEliminateTitle =>
      _t('Konfirmasi Eliminasi', 'Confirm Elimination');
  static String get confirmEliminateButton =>
      _t('Ya, Eliminasi', 'Yes, Eliminate');
  static String get skipVoteButton => _t('Lewati Voting', 'Skip Vote');
  static String get confirmSkipVoteTitle =>
      _t('Konfirmasi Lewati Voting', 'Confirm Skip Vote');
  static String get confirmSkipVoteMessage => _t(
    'Apakah semua sepakat untuk melewati voting? Tidak ada pemain yang dieliminasi dan permainan lanjut ke ronde berikutnya.',
    'Does everyone agree to skip voting? Nobody will be eliminated and the game moves to the next round.',
  );
  static String get confirmSkipVoteButton => _t('Ya, Lewati', 'Yes, Skip');

  // Elimination Screen
  static String get eliminationTitle => _t('Hasil Voting', 'Voting Result');
  static String get revealedRoleLabel => _t('Peran sebenarnya', 'True role');
  static String get eliminationCivilianMessage => _t(
    'Warga tidak bersalah telah tereliminasi. Penyusup masih bersembunyi di antara kalian!',
    'An innocent Civilian was eliminated. The impostor is still hiding among you!',
  );
  static String get eliminationImpostorMessage => _t(
    'Penyusup berhasil tertangkap oleh warga!',
    'An Impostor has been caught by the Civilians!',
  );
  static String get eliminationMrWhiteMessage => _t(
    'Mr. White tertangkap! Ia punya satu kesempatan menebak kata Civilian untuk mencuri kemenangan.',
    'Mr. White was caught! They get one chance to guess the Civilian word and steal the win.',
  );
  static String get mrWhiteGuessPrompt =>
      _t('Tebak kata Civilian', 'Guess the Civilian word');
  static String get mrWhiteGuessHint =>
      _t('Ketik tebakan kata Civilian', 'Type your guess for the Civilian word');
  static String get submitGuessButton => _t('Kirim Tebakan', 'Submit Guess');
  static String get mrWhiteGuessCorrectMessage => _t(
    'Tebakan benar! Mr. White berhasil menebak kata Civilian dan memenangkan permainan!',
    'Correct guess! Mr. White guessed the Civilian word and steals the victory!',
  );
  static String get mrWhiteGuessWrongMessage => _t(
    'Tebakan salah! Mr. White gagal menebak kata Civilian.',
    'Wrong guess! Mr. White failed to guess the Civilian word.',
  );
  static String get continueNextRound =>
      _t('Lanjut ke Ronde Berikutnya', 'Continue to Next Round');
  static String get seeFinalResult => _t('Lihat Hasil Akhir', 'See Final Result');

  // Result Screen
  static String get resultTitle => _t('Hasil Permainan', 'Game Results');
  static String get civilianWinsTitle =>
      _t('Civilian Menang!', 'Civilians Win!');
  static String get civilianWinsSubtitle => _t(
    'Semua Impostor dan Mr. White berhasil dieliminasi oleh warga.',
    'All Impostors and Mr. White have been eliminated.',
  );
  static String get impostorWinsTitle =>
      _t('Impostor Menang!', 'Impostors Win!');
  static String get impostorWinsSubtitle => _t(
    'Jumlah Impostor yang bertahan sudah menyamai atau melebihi Civilian.',
    'Surviving Impostors now equal or outnumber the Civilians.',
  );
  static String get mrWhiteWinsTitle =>
      _t('Mr. White Menang!', 'Mr. White Wins!');
  static String get mrWhiteWinsByGuessSubtitle => _t(
    'Mr. White berhasil menebak kata rahasia Civilian dengan tepat!',
    'Mr. White accurately guessed the Civilians\' secret word!',
  );
  static String get mrWhiteWinsBySurvivalSubtitle => _t(
    'Mr. White berhasil bertahan hingga 2 pemain terakhir tanpa Impostor tersisa!',
    'Mr. White survived down to the final 2 players with no Impostors left!',
  );
  static String get noWordLabel => _t('Tanpa kata', 'No word');
  static String get secretWordsSection => _t('Kata Rahasia', 'Secret Words');
  static String get civilianWordLabel => _t('Kata Civilian', 'Civilian Word');
  static String get impostorWordLabel => _t('Kata Impostor', 'Impostor Word');
  static String get allPlayersRoleSection =>
      _t('Peran Semua Pemain', 'All Player Roles');
  static String get statusAlive => _t('Masih hidup', 'Alive');
  static String get statusEliminated => _t('Tereliminasi', 'Eliminated');
  static String get challengeLosersHeader =>
      _t('Pemain yang Kena Tantangan', 'Players Facing Penalty');
  static String get proceedToChallenge =>
      _t('Lanjut ke Tantangan', 'Proceed to Challenge');
  static String get playAgainSamePlayers =>
      _t('Main Lagi (Pemain Sama)', 'Play Again (Same Players)');
  static String get resetSetup => _t('Pengaturan Ulang', 'Back to Setup');

  // Word Bank Screen
  static String get addWordPairHeader =>
      _t('Tambah pasangan kata baru', 'Add new word pair');
  static String get firstWordHint =>
      _t('Kata pertama (misal: Kopi)', 'First word (e.g., Coffee)');
  static String get secondWordHint =>
      _t('Kata kedua (misal: Teh)', 'Second word (e.g., Tea)');
  static String get addWordPairButton =>
      _t('Tambah Pasangan Kata', 'Add Word Pair');
  static String get customWordsHeader => _t('Kata buatanmu', 'Your custom words');
  static String get emptyCustomWords => _t(
    'Belum ada pasangan kata buatan sendiri. Tambahkan di atas!',
    'No custom word pairs yet. Add your first pair above!',
  );
  static String get defaultWordsHeader => _t('Kata bawaan', 'Default words');
  static String get wordValidationEmpty =>
      _t('Kedua kata harus diisi', 'Both words must be filled in');
  static String get wordValidationSame =>
      _t('Kedua kata tidak boleh sama', 'Both words cannot be identical');
  static String get wordValidationTooLong =>
      _t('Kata maksimal 24 karakter', 'Each word can be at most 24 characters');
  static String get wordValidationDuplicate =>
      _t('Pasangan kata ini sudah ada di bank', 'This word pair already exists');
  static String get wordAddedSuccess =>
      _t('Pasangan kata berhasil ditambahkan', 'Word pair added successfully');
  static String get deleteWordConfirmMessage => _t(
    'Apakah Anda yakin ingin menghapus kata ini?',
    'Are you sure you want to delete this word pair?',
  );
  static String get deleteWordButton => _t('Hapus', 'Delete');

  // Sidebar Guide (Cara Main & Aturan)
  static String get guideHeaderTitle =>
      _t('Panduan Permainan', 'Game Guide');
  static String get closeGuideTooltip => _t('Tutup panduan', 'Close guide');
  static String get howToPlayTab => _t('Cara Main', 'How to Play');
  static String get rulesTab => _t('Aturan', 'Rules');
  static String get howToPlayTabSemanticLabel =>
      _t('Tab Cara Main', 'How to Play Tab');
  static String get rulesTabSemanticLabel => _t('Tab Aturan', 'Rules Tab');

  static String get howToPlayStep1 => _t(
    'Tiap pemain dapat kata rahasia secara bergiliran, jangan diperlihatkan ke pemain lain.',
    'Each player views their secret word in turn. Keep it hidden from everyone else.',
  );
  static String get howToPlayStep2 => _t(
    'Warga dapat kata yang sama, Impostor dapat kata mirip tapi beda, Mr. White tidak dapat kata sama sekali.',
    'Civilians share the same word, Impostors get a similar word, and Mr. White gets no word at all.',
  );
  static String get howToPlayStep3 => _t(
    'Bergiliran, tiap pemain menyebut satu petunjuk tentang katanya tanpa menyebut kata itu langsung.',
    'Take turns giving one subtle clue about your word without saying the word itself.',
  );
  static String get howToPlayStep4 => _t(
    'Setelah semua memberi petunjuk, diskusikan siapa yang mencurigakan.',
    'Once everyone has given a clue, discuss and debate who sounds suspicious.',
  );
  static String get howToPlayStep5 => _t(
    'Voting. Pemain dengan suara terbanyak tereliminasi dan perannya dibuka.',
    'Vote openly. The player with the most votes is eliminated and their role is revealed.',
  );
  static String get howToPlayStep6 => _t(
    'Ulangi dari langkah 3 sampai ada pemenang.',
    'Repeat from step 3 until one side wins.',
  );

  static List<String> get howToPlaySteps => [
    howToPlayStep1,
    howToPlayStep2,
    howToPlayStep3,
    howToPlayStep4,
    howToPlayStep5,
    howToPlayStep6,
  ];

  static String get ruleItem1 => _t(
    'Warga menang kalau semua Impostor dan Mr. White sudah tereliminasi.',
    'Civilians win once every Impostor and Mr. White has been eliminated.',
  );
  static String get ruleItem2 => _t(
    'Impostor menang kalau bertahan sampai jumlahnya sama dengan warga yang tersisa.',
    'Impostors win if they survive until their count equals the remaining Civilians.',
  );
  static String get ruleItem3 => _t(
    'Mr. White yang tereliminasi boleh menebak kata warga satu kali. Kalau benar, dia menang sendiri.',
    'When eliminated, Mr. White gets one shot to guess the Civilian word to steal a solo win.',
  );
  static String get ruleItem4 => _t(
    'Dilarang menyebut kata rahasia secara langsung atau terjemahannya.',
    'Never say the secret word directly or use a direct translation of it.',
  );
  static String get ruleItem5 => _t(
    'Petunjuk jangan terlalu jelas, supaya Impostor dan Mr. White tidak gampang menebak.',
    'Keep clues clever—too obvious and Impostors or Mr. White will figure out your word.',
  );
  static String get ruleItem6 => _t(
    'Kalau suara seri, voting diulang hanya di antara pemain yang seri.',
    'If the vote ties, hold a revote strictly among the tied suspects.',
  );

  static List<String> get ruleItems => [
    ruleItem1,
    ruleItem2,
    ruleItem3,
    ruleItem4,
    ruleItem5,
    ruleItem6,
  ];

  // Dynamic format helpers
  static String playerCountValue(int count) =>
      _t('$count pemain', '$count players');
  static String defaultPlayerName(int number) => 'Player $number';
  static String playerNameFieldLabel(int number) =>
      _t('Nama pemain $number', 'Player $number name');
  static String roleCompositionInfo(int count) {
    final civilians = count - 1;
    return _t(
      '1 Impostor dan $civilians Civilian',
      '1 Impostor and $civilians Civilians',
    );
  }

  static String roleCompositionSummary({
    required int total,
    required int civilian,
    required int impostor,
    required int mrWhite,
  }) => _t(
    '$total pemain: $civilian Civilian, $impostor Impostor, $mrWhite Mr. White',
    '$total players: $civilian Civilian, $impostor Impostor, $mrWhite Mr. White',
  );

  static String riskyCivilianLessThanOne(int civilian) => _t(
    'Jumlah Civilian ($civilian) kurang dari 1. Kurangi Impostor atau Mr. White, atau tambah pemain.',
    'Civilian count ($civilian) is less than 1. Reduce Impostors or Mr. White, or add players.',
  );

  static String riskyImpostorExceedsCivilian(int impostor, int civilian) => _t(
    'Jumlah Impostor ($impostor) melebihi Civilian ($civilian). Kurangi Impostor atau tambah pemain.',
    'Impostor count ($impostor) exceeds Civilians ($civilian). Reduce Impostors or add players.',
  );

  static String riskyImpostorLessThanOne(int impostor) => _t(
    'Jumlah Impostor ($impostor) minimal harus 1.',
    'Impostor count ($impostor) must be at least 1.',
  );

  static String riskyMrWhiteNegative(int mrWhite) => _t(
    'Jumlah Mr. White ($mrWhite) tidak boleh negatif.',
    'Mr. White count ($mrWhite) cannot be negative.',
  );

  static String playerProgress(int current, int total) =>
      _t('Pemain $current dari $total', 'Player $current of $total');
  static String turnOf(String name) => _t('Giliran: $name', 'Turn: $name');
  static String roundTitle(int round) => _t('Ronde $round', 'Round $round');
  static String timerMinutesOption(int minutes) =>
      _t('$minutes menit', '$minutes min');
  static String eliminatePlayerButton(String name) =>
      _t('Eliminasi $name', 'Eliminate $name');
  static String confirmEliminateMessage(String name) => _t(
    'Apakah semua sepakat untuk mengeliminasi $name?',
    'Does everyone agree to eliminate $name?',
  );
  static String playerEliminatedHeadline(String name) =>
      _t('$name tereliminasi', '$name was eliminated');
  static String playerWasRole(String name, String role) =>
      _t('$name adalah $role', '$name was $role');
  static String challengeTurnProgress(int current, int total) =>
      _t('Giliran $current dari $total', 'Turn $current of $total');
  static String wordCountBadge(int count) =>
      _t('$count pasang', '$count ${count == 1 ? 'pair' : 'pairs'}');
  static String deletePairSemanticLabel(String a, String b) =>
      _t('Hapus pasangan $a dan $b', 'Delete pair $a and $b');
  static String selectSuspectSemanticLabel(String name, bool selected) =>
      selected
      ? _t('$name, dipilih sebagai tersangka', '$name, selected as suspect')
      : _t('Pilih $name', 'Select $name');

  static List<String> get allCurrent => [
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
    wordBankSourceLabel,
    wordSourceDefault,
    wordSourceCustom,
    wordSourceDefaultSemanticLabel,
    wordSourceCustomSemanticLabel,
    emptyCustomWordsSnackbar,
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
    roleMrWhite,
    modeAuto,
    modeCustom,
    modeAutoSemanticLabel,
    modeCustomSemanticLabel,
    threePlayersWarning,
    compositionAdjustedSnackbar,
    riskyCompositionDialogTitle,
    changeCompositionButton,
    decreaseImpostorSemanticLabel,
    increaseImpostorSemanticLabel,
    decreaseMrWhiteSemanticLabel,
    increaseMrWhiteSemanticLabel,
    autoCalculatedBadge,
    passPhoneInstruction,
    tapToRevealPrompt,
    secretWordHeader,
    mrWhiteNoWordMessage,
    rememberWordHint,
    mrWhiteRememberHint,
    showWordButton,
    hideAndNextButton,
    hideAndStartDiscussionButton,
    clueOrderHeader,
    proceedToDiscussion,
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
    skipVoteButton,
    confirmSkipVoteTitle,
    confirmSkipVoteMessage,
    confirmSkipVoteButton,
    eliminationTitle,
    revealedRoleLabel,
    eliminationCivilianMessage,
    eliminationImpostorMessage,
    eliminationMrWhiteMessage,
    mrWhiteGuessPrompt,
    mrWhiteGuessHint,
    submitGuessButton,
    mrWhiteGuessCorrectMessage,
    mrWhiteGuessWrongMessage,
    continueNextRound,
    seeFinalResult,
    resultTitle,
    civilianWinsTitle,
    civilianWinsSubtitle,
    impostorWinsTitle,
    impostorWinsSubtitle,
    mrWhiteWinsTitle,
    mrWhiteWinsByGuessSubtitle,
    mrWhiteWinsBySurvivalSubtitle,
    noWordLabel,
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
    howToPlayStep6,
    ruleItem1,
    ruleItem2,
    ruleItem3,
    ruleItem4,
    ruleItem5,
    ruleItem6,
  ];

  static List<String> get all => allCurrent;
}
