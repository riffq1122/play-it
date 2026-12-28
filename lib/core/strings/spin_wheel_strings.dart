import 'app_locale.dart';

abstract final class SpinWheelStrings {
  static String _t(String id, String en) => AppLocale.tr(id, en);

  // General & Screen Header
  static const title = 'Spin Wheel';
  static String get subtitle => _t(
    'Putar roda tantangan bersama teman',
    'Spin the challenge wheel with friends',
  );
  static String get backButtonSemanticLabel => _t('Kembali', 'Back');
  static String get editWheelSemanticLabel =>
      _t('Atur tantangan roda', 'Customize wheel challenges');
  static String get choosePresetSemanticLabel =>
      _t('Pilih paket tantangan roda', 'Choose wheel challenge pack');
  static String get spinHubSemanticLabel =>
      _t('Putar roda tantangan', 'Spin challenge wheel');
  static String get spinButtonLabel => _t('Putar Roda', 'Spin the Wheel');
  static String get spinningLabel => _t('Sedang memutar...', 'Spinning...');
  static String get punishmentSubtitle => _t(
    'Putar roda untuk menentukan tantangan hukuman',
    'Spin the wheel to decide the penalty challenge',
  );
  static String get handSlapPunishmentSubtitle => _t(
    'Hukuman putar roda untuk pemain dengan skor terendah',
    'Spin wheel penalty for the lowest-scoring player',
  );
  static String get ludoPunishmentSubtitle => _t(
    'Putar roda hukuman untuk pemain peringkat terakhir',
    'Spin wheel penalty for the last-place player',
  );
  static String get punishmentReadyPrompt => _t(
    'Ketuk roda atau tombol untuk memutar tantanganmu',
    'Tap the wheel or button to spin your penalty',
  );

  // Status & Prompt Banner
  static String get readyBadge => _t('Siap diputar', 'Ready to spin');
  static String get spinningBadge => _t('Berputar', 'Spinning');
  static String get resultBadge => _t('Hasil putaran', 'Spin result');
  static String get readyPrompt => _t(
    'Ketuk roda atau tombol untuk mulai memutar',
    'Tap the wheel or button to start spinning',
  );
  static String get resultDialogTitle =>
      _t('Tantangan Terpilih!', 'Selected Challenge!');
  static String get spinAgainButton => _t('Putar Lagi', 'Spin Again');
  static String get closeButton => _t('Tutup', 'Close');
  static String get needMoreItemsHint => _t(
    'Tambahkan minimal 2 tantangan untuk memutar roda.',
    'Add at least 2 challenges to spin the wheel.',
  );

  // Preset Picker Sheet
  static String get presetSheetTitle =>
      _t('Pilih Sumber Tantangan', 'Choose Challenge Source');
  static String get presetSectionLabel =>
      _t('Pilihan dari game', 'Built-in packs');
  static String get customSectionLabel =>
      _t('Kustom sesuka hati', 'Customize your own');
  static String get customModeTitle =>
      _t('Tantangan Kustom', 'Custom Challenges');
  static String get customModeSubtitle => _t(
    'Buat dan ubah sendiri daftar tantanganmu',
    'Create and edit your own list of challenges',
  );
  static String get editCustomButton => _t('Kelola Kustom', 'Manage Custom');

  // Built-in Preset Packs
  static String get presetPartyTitle =>
      _t('Tantangan Pesta', 'Party Penalties');
  static String get presetPartySubtitle => _t(
    'Hukuman seru dan lucu untuk rame-rame',
    'Hilarious party dares for the whole group',
  );
  static String get presetTodTitle => 'Truth or Dare Mini';
  static String get presetTodSubtitle => _t(
    'Campuran jujur dan berani dalam satu roda',
    'Quick mix of truths and dares on one wheel',
  );
  static String get presetHangoutTitle =>
      _t('Nongkrong & Makan', 'Hangout & Treats');
  static String get presetHangoutSubtitle => _t(
    'Biar roda yang menentukan siapa yang traktir',
    'Let the wheel decide who treats or helps out',
  );

  // Custom Editor Screen
  static String get editorTitle =>
      _t('Atur Tantangan', 'Manage Challenges');
  static String get editorSubtitle => _t(
    'Pilih paket bawaan game atau buat roda kustom sesuka hatimu',
    'Pick a built-in pack or craft your own custom wheel',
  );
  static String get modePresetTab => _t('Paket Game', 'Game Packs');
  static String get modeCustomTab => _t('Kustom', 'Custom');
  static String get addChallengeHeader =>
      _t('Tambah tantangan baru', 'Add new challenge');
  static String get addChallengeHint => _t(
    'Tulis tantangan (misal: Nyanyi reff lagu favorit)',
    'Write a challenge (e.g., Sing the chorus of your favorite song)',
  );
  static String get addChallengeButton =>
      _t('Tambah ke Roda', 'Add to Wheel');
  static String get editChallengeDialogTitle =>
      _t('Ubah Tantangan', 'Edit Challenge');
  static String get saveButton => _t('Simpan', 'Save');
  static String get cancelButton => _t('Batal', 'Cancel');
  static String get deleteButton => _t('Hapus', 'Delete');
  static String get customListHeader =>
      _t('Daftar tantangan kustom', 'Custom challenges list');
  static String get emptyCustomList => _t(
    'Belum ada tantangan kustom. Tambahkan di atas atau salin dari paket game.',
    'No custom challenges yet. Add one above or copy from a game pack.',
  );
  static String get copyFromPresetHeader =>
      _t('Salin cepat dari paket game', 'Quick copy from game pack');
  static String get copiedPresetFeedback => _t(
    'Tantangan dari paket berhasil disalin ke kustom.',
    'Pack challenges copied to your custom wheel.',
  );
  static String get resetCustomButton =>
      _t('Hapus Semua Kustom', 'Clear All Custom');
  static String get resetCustomConfirmTitle =>
      _t('Hapus semua tantangan kustom?', 'Clear all custom challenges?');
  static String get resetCustomConfirmMessage => _t(
    'Daftar tantangan kustommu akan dikosongkan.',
    'Your custom challenge list will be emptied.',
  );
  static String get useThisWheelButton =>
      _t('Gunakan Roda Ini', 'Use This Wheel');
  static String get activePresetBadge => _t('Aktif', 'Active');

  // Validation & Feedback
  static String get validationEmpty =>
      _t('Teks tantangan tidak boleh kosong', 'Challenge text cannot be empty');
  static String get validationTooLong => _t(
    'Teks tantangan maksimal 60 karakter',
    'Challenge text can be at most 60 characters',
  );
  static String get validationDuplicate => _t(
    'Tantangan ini sudah ada di roda',
    'This challenge is already on the wheel',
  );
  static String get validationMaxItems => _t(
    'Maksimal 12 tantangan dalam satu roda',
    'A wheel can hold at most 12 challenges',
  );
  static String get addedSuccess =>
      _t('Tantangan berhasil ditambahkan', 'Challenge added successfully');
  static String get updatedSuccess =>
      _t('Tantangan berhasil diperbarui', 'Challenge updated successfully');

  // Dynamic helpers
  static String itemCountBadge(int count) => _t(
    '$count tantangan',
    '$count ${count == 1 ? 'challenge' : 'challenges'}',
  );
  static String editItemSemanticLabel(String text) =>
      _t('Ubah tantangan $text', 'Edit challenge $text');
  static String deleteItemSemanticLabel(String text) =>
      _t('Hapus tantangan $text', 'Delete challenge $text');
  static String selectPresetSemanticLabel(String title, int count) => _t(
    'Pilih paket $title berisi $count tantangan',
    'Select $title pack with $count challenges',
  );

  static List<String> get allCurrent => [
    title,
    subtitle,
    backButtonSemanticLabel,
    editWheelSemanticLabel,
    choosePresetSemanticLabel,
    spinHubSemanticLabel,
    spinButtonLabel,
    spinningLabel,
    punishmentSubtitle,
    handSlapPunishmentSubtitle,
    ludoPunishmentSubtitle,
    punishmentReadyPrompt,
    readyBadge,
    spinningBadge,
    resultBadge,
    readyPrompt,
    resultDialogTitle,
    spinAgainButton,
    closeButton,
    needMoreItemsHint,
    presetSheetTitle,
    presetSectionLabel,
    customSectionLabel,
    customModeTitle,
    customModeSubtitle,
    editCustomButton,
    presetPartyTitle,
    presetPartySubtitle,
    presetTodTitle,
    presetTodSubtitle,
    presetHangoutTitle,
    presetHangoutSubtitle,
    editorTitle,
    editorSubtitle,
    modePresetTab,
    modeCustomTab,
    addChallengeHeader,
    addChallengeHint,
    addChallengeButton,
    editChallengeDialogTitle,
    saveButton,
    cancelButton,
    deleteButton,
    customListHeader,
    emptyCustomList,
    copyFromPresetHeader,
    copiedPresetFeedback,
    resetCustomButton,
    resetCustomConfirmTitle,
    resetCustomConfirmMessage,
    useThisWheelButton,
    activePresetBadge,
    validationEmpty,
    validationTooLong,
    validationDuplicate,
    validationMaxItems,
    addedSuccess,
    updatedSuccess,
  ];

  static List<String> get all => allCurrent;
}
