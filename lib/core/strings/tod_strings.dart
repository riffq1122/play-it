abstract final class TodStrings {
  // General & Standalone Screen
  static const title = 'Truth or Dare';
  static const subtitle = 'Pilih kartu biru untuk Truth atau ungu untuk Dare';
  static const cardBankTooltip = 'Bank kartu';
  static const chooseCardPrompt = 'Ketuk salah satu kartu untuk membuka tantangan';
  static const truthLabel = 'Truth';
  static const dareLabel = 'Dare';
  static const truthCardHint = 'Kartu Biru (Jujur)';
  static const dareCardHint = 'Kartu Ungu (Berani)';
  static const drawAgainButton = 'Tarik Kartu Lagi';
  static const pickAgainButton = 'Pilih kembali kartu';
  static const flipCardSemanticLabel = 'Ketuk kartu untuk membuka';

  // SVG Asset Paths
  static const svgBackDare = 'assets/svg/Group 15.svg';
  static const svgBackTruth = 'assets/svg/Group 16.svg';
  static const svgFrontTruth = 'assets/svg/Group 17.svg';
  static const svgFrontDare = 'assets/svg/Group 18.svg';
  static const svgLabelTruth = 'assets/svg/Group 19.svg';
  static const svgLabelDare = 'assets/svg/Group 20.svg';
  static const rivSparkle = 'assets/riv/sparkle.riv';

  // Cover Card Artwork Copy
  static const cardCoverTruth = 'TRUTH';
  static const cardCoverOr = 'or';
  static const cardCoverDare = 'DARE';
  static const cardCoverTagline = 'are ya ready for play with it?';

  // Semantics
  static const pickTruthSemanticLabel = 'Pilih kartu Truth warna biru, tombol';
  static const pickDareSemanticLabel = 'Pilih kartu Dare warna ungu, tombol';
  static const todBankMenuTitle = 'Bank Kartu ToD';
  static const todBankMenuSubtitle = 'Tambah pertanyaan Truth atau tantangan Dare';
  static const todBankMenuSemanticLabel =
      'Bank Kartu Truth or Dare, kelola pertanyaan dan tantangan';

  // Impostor Challenge Flow
  static const impostorChallengeSubtitle =
      'Setiap pemain yang kalah wajib memilih 1 kartu Truth atau Dare';
  static const nextLoserButton = 'Pemain Berikutnya';
  static const finishChallengesButton = 'Selesai Tantangan';
  static const allChallengesDoneTitle = 'Semua tantangan selesai!';
  static const allChallengesDoneSubtitle =
      'Seluruh pemain yang kalah sudah menjalani hukuman Truth or Dare.';

  // Card Bank Screen
  static const bankTitle = 'Bank kartu ToD';
  static const bankDescription =
      'Kelola pertanyaan Truth dan tantangan Dare untuk permainan';
  static const addCardHeader = 'Tambah kartu baru';
  static const selectCategoryLabel = 'Kategori kartu';
  static const promptInputHintTruth =
      'Tulis pertanyaan Truth (misal: Apa rahasia terlucumu?)';
  static const promptInputHintDare =
      'Tulis tantangan Dare (misal: Tirukan suara kucing 10 detik!)';
  static const addCardButton = 'Tambah Kartu';
  static const customCardsHeader = 'Kartu buatanmu';
  static const emptyCustomCards =
      'Belum ada kartu buatan sendiri. Tambahkan di atas!';
  static const defaultCardsHeader = 'Kartu bawaan';
  static const validationEmpty = 'Isi teks kartu tidak boleh kosong';
  static const validationTooLong = 'Teks kartu maksimal 140 karakter';
  static const validationDuplicate = 'Kartu dengan isi ini sudah ada di bank';
  static const cardAddedSuccess = 'Kartu berhasil ditambahkan';
  static const deleteCardConfirmTitle =
      'Apakah Anda yakin ingin menghapus kartu ini?';
  static const deleteCardButton = 'Hapus';

  // Difficulty & Packages
  static const difficultyMenuTitle = 'Pilihan kesulitan';
  static const difficultyLabel = 'Tingkat kesulitan';
  static const allDifficulties = 'Semua';
  static const allDifficultiesSubtitle = 'Gabungan seluruh paket tantangan';
  static const difficultyEasy = 'Mudah';
  static const difficultyMedium = 'Sedang';
  static const difficultyHard = 'Sulit';
  static const packEasyTitle = 'Paket Santai';
  static const packEasySubtitle = 'Tantangan santai dan menyenangkan';
  static const packMediumTitle = 'Paket Seru';
  static const packMediumSubtitle = 'Tantangan seru dan lebih berani';
  static const packHardTitle = 'Paket Ekstrem';
  static const packHardSubtitle = 'Tantangan ekstrem dan rahasia terdalam';
  static const selectDifficultySemanticLabel = 'Pilih tingkat kesulitan tantangan';
  static const backButtonSemanticLabel = 'Kembali';
  static const spinRandomSemanticLabel = 'Putar acak Truth atau Dare, tombol';
  static const spinRandomButtonText = 'ACAK';

  // Dynamic format helpers
  static String cardCountBadge(int count) => '$count kartu';
  static String deleteCardSemanticLabel(String typeLabel, String text) =>
      'Hapus kartu $typeLabel: $text';
  static String revealedCardSemanticLabel(String typeLabel, String text) =>
      'Kartu $typeLabel terbuka: $text';

  /// Daftar seluruh teks konstan untuk pengujian bebas emoji
  static const List<String> all = [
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
}
