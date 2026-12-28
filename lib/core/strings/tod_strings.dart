import 'app_locale.dart';

abstract final class TodStrings {
  static String _t(String id, String en) => AppLocale.tr(id, en);

  // General & Standalone Screen
  static const title = 'Truth or Dare';
  static String get subtitle => _t(
    'Pilih kartu biru untuk Truth atau ungu untuk Dare',
    'Pick the blue card for Truth or purple for Dare',
  );
  static String get cardBankTooltip => _t('Bank kartu', 'Card bank');
  static String get chooseCardPrompt => _t(
    'Ketuk salah satu kartu untuk membuka tantangan',
    'Tap a card to reveal your challenge',
  );
  static const truthLabel = 'Truth';
  static const dareLabel = 'Dare';
  static String get truthCardHint => _t('Kartu Biru (Jujur)', 'Blue Card (Truth)');
  static String get dareCardHint => _t('Kartu Ungu (Berani)', 'Purple Card (Dare)');
  static String get drawAgainButton => _t('Tarik Kartu Lagi', 'Draw Another Card');
  static String get pickAgainButton => _t('Pilih kembali kartu', 'Pick another card');
  static String get flipCardSemanticLabel =>
      _t('Ketuk kartu untuk membuka', 'Tap card to flip');

  // SVG Asset Paths
  static const svgBackDare = 'assets/svg/Group 15.svg';
  static const svgBackTruth = 'assets/svg/Group 16.svg';
  static const svgFrontTruth = 'assets/svg/Group 17.svg';
  static const svgFrontDare = 'assets/svg/Group 18.svg';
  static const svgLabelTruth = 'assets/svg/Group 19.svg';
  static const svgLabelDare = 'assets/svg/Group 20.svg';

  // Cover Card Artwork Copy
  static const cardCoverTruth = 'TRUTH';
  static const cardCoverOr = 'or';
  static const cardCoverDare = 'DARE';
  static const cardCoverTagline = 'are ya ready for play with it?';

  // Semantics
  static String get pickTruthSemanticLabel =>
      _t('Pilih kartu Truth warna biru, tombol', 'Pick blue Truth card, button');
  static String get pickDareSemanticLabel =>
      _t('Pilih kartu Dare warna ungu, tombol', 'Pick purple Dare card, button');
  static String get todBankMenuTitle => _t('Bank Kartu ToD', 'ToD Card Bank');
  static String get todBankMenuSubtitle => _t(
    'Tambah pertanyaan Truth atau tantangan Dare',
    'Add custom Truth questions or Dare challenges',
  );
  static String get todBankMenuSemanticLabel => _t(
    'Bank Kartu Truth or Dare, kelola pertanyaan dan tantangan',
    'Truth or Dare Card Bank, manage questions and challenges',
  );

  // Impostor Challenge Flow
  static String get impostorChallengeSubtitle => _t(
    'Setiap pemain yang kalah wajib memilih 1 kartu Truth atau Dare',
    'Each losing player must draw 1 Truth or Dare card',
  );
  static String get nextLoserButton => _t('Pemain Berikutnya', 'Next Player');
  static String get finishChallengesButton =>
      _t('Selesai Tantangan', 'Finish Challenge');
  static String get allChallengesDoneTitle =>
      _t('Semua tantangan selesai!', 'All challenges completed!');
  static String get allChallengesDoneSubtitle => _t(
    'Seluruh pemain yang kalah sudah menjalani hukuman Truth or Dare.',
    'All losing players have completed their Truth or Dare penalty.',
  );

  // Card Bank Screen
  static String get bankTitle => _t('Bank kartu ToD', 'ToD Card Bank');
  static String get bankDescription => _t(
    'Kelola pertanyaan Truth dan tantangan Dare untuk permainan',
    'Manage Truth questions and Dare challenges for your sessions',
  );
  static String get addCardHeader => _t('Tambah kartu baru', 'Add new card');
  static String get selectCategoryLabel => _t('Kategori kartu', 'Card category');
  static String get promptInputHintTruth => _t(
    'Tulis pertanyaan Truth (misal: Apa rahasia terlucumu?)',
    'Write a Truth question (e.g., What is your funniest secret?)',
  );
  static String get promptInputHintDare => _t(
    'Tulis tantangan Dare (misal: Tirukan suara kucing 10 detik!)',
    'Write a Dare challenge (e.g., Meow like a cat for 10 seconds!)',
  );
  static String get addCardButton => _t('Tambah Kartu', 'Add Card');
  static String get customCardsHeader => _t('Kartu buatanmu', 'Your custom cards');
  static String get emptyCustomCards => _t(
    'Belum ada kartu buatan sendiri. Tambahkan di atas!',
    'No custom cards yet. Add your own card above!',
  );
  static String get defaultCardsHeader => _t('Kartu bawaan', 'Default cards');
  static String get validationEmpty =>
      _t('Isi teks kartu tidak boleh kosong', 'Card text cannot be empty');
  static String get validationTooLong => _t(
    'Teks kartu maksimal 140 karakter',
    'Card text can be at most 140 characters',
  );
  static String get validationDuplicate => _t(
    'Kartu dengan isi ini sudah ada di bank',
    'A card with this text already exists',
  );
  static String get cardAddedSuccess =>
      _t('Kartu berhasil ditambahkan', 'Card added successfully');
  static String get deleteCardConfirmTitle => _t(
    'Apakah Anda yakin ingin menghapus kartu ini?',
    'Are you sure you want to delete this card?',
  );
  static String get deleteCardButton => _t('Hapus', 'Delete');

  // Difficulty & Packages
  static String get difficultyMenuTitle =>
      _t('Pilihan kesulitan', 'Difficulty mode');
  static String get difficultyLabel =>
      _t('Tingkat kesulitan', 'Difficulty level');
  static String get allDifficulties => _t('Semua', 'All');
  static String get allDifficultiesSubtitle => _t(
    'Gabungan seluruh paket tantangan',
    'Combined deck from all challenge packs',
  );
  static String get difficultyEasy => _t('Mudah', 'Easy');
  static String get difficultyMedium => _t('Sedang', 'Medium');
  static String get difficultyHard => _t('Sulit', 'Hard');
  static String get packEasyTitle => _t('Paket Santai', 'Chill Pack');
  static String get packEasySubtitle => _t(
    'Tantangan santai dan menyenangkan',
    'Lighthearted and fun icebreakers',
  );
  static String get packMediumTitle => _t('Paket Seru', 'Party Pack');
  static String get packMediumSubtitle => _t(
    'Tantangan seru dan lebih berani',
    'Lively questions and bolder dares',
  );
  static String get packHardTitle => _t('Paket Ekstrem', 'Extreme Pack');
  static String get packHardSubtitle => _t(
    'Tantangan ekstrem dan rahasia terdalam',
    'Wild dares and deep confessions',
  );
  static String get selectDifficultySemanticLabel =>
      _t('Pilih tingkat kesulitan tantangan', 'Select challenge difficulty');
  static String get backButtonSemanticLabel => _t('Kembali', 'Back');
  static String get spinRandomSemanticLabel =>
      _t('Putar acak Truth atau Dare, tombol', 'Random Truth or Dare, button');
  static String get spinRandomButtonText => _t('ACAK', 'RANDOM');

  // Dynamic format helpers
  static String cardCountBadge(int count) =>
      _t('$count kartu', '$count ${count == 1 ? 'card' : 'cards'}');
  static String deleteCardSemanticLabel(String typeLabel, String text) =>
      _t('Hapus kartu $typeLabel: $text', 'Delete $typeLabel card: $text');
  static String revealedCardSemanticLabel(String typeLabel, String text) =>
      _t('Kartu $typeLabel terbuka: $text', '$typeLabel card revealed: $text');
  static String categoryOptionSemanticLabel(String label, bool selected) => _t(
    '$label, ${selected ? 'dipilih' : 'pilih kategori'}',
    '$label, ${selected ? 'selected' : 'select category'}',
  );

  static List<String> get allCurrent => [
    title,
    subtitle,
    cardBankTooltip,
    chooseCardPrompt,
    truthLabel,
    dareLabel,
    truthCardHint,
    dareCardHint,
    drawAgainButton,
    pickAgainButton,
    flipCardSemanticLabel,
    cardCoverTruth,
    cardCoverOr,
    cardCoverDare,
    cardCoverTagline,
    pickTruthSemanticLabel,
    pickDareSemanticLabel,
    todBankMenuTitle,
    todBankMenuSubtitle,
    todBankMenuSemanticLabel,
    impostorChallengeSubtitle,
    nextLoserButton,
    finishChallengesButton,
    allChallengesDoneTitle,
    allChallengesDoneSubtitle,
    bankTitle,
    bankDescription,
    addCardHeader,
    selectCategoryLabel,
    promptInputHintTruth,
    promptInputHintDare,
    addCardButton,
    customCardsHeader,
    emptyCustomCards,
    defaultCardsHeader,
    validationEmpty,
    validationTooLong,
    validationDuplicate,
    cardAddedSuccess,
    deleteCardConfirmTitle,
    deleteCardButton,
    difficultyMenuTitle,
    difficultyLabel,
    allDifficulties,
    allDifficultiesSubtitle,
    difficultyEasy,
    difficultyMedium,
    difficultyHard,
    packEasyTitle,
    packEasySubtitle,
    packMediumTitle,
    packMediumSubtitle,
    packHardTitle,
    packHardSubtitle,
    selectDifficultySemanticLabel,
    backButtonSemanticLabel,
    spinRandomSemanticLabel,
    spinRandomButtonText,
  ];

  static List<String> get all => allCurrent;
}
