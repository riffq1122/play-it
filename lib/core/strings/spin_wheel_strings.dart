abstract final class SpinWheelStrings {
  // General & Screen Header
  static const title = 'Spin Wheel';
  static const subtitle = 'Putar roda tantangan bersama teman';
  static const backButtonSemanticLabel = 'Kembali';
  static const editWheelSemanticLabel = 'Atur tantangan roda';
  static const choosePresetSemanticLabel = 'Pilih paket tantangan roda';
  static const spinHubSemanticLabel = 'Putar roda tantangan';
  static const spinButtonLabel = 'Putar Roda';
  static const spinningLabel = 'Sedang memutar...';
  static const punishmentSubtitle =
      'Putar roda untuk menentukan tantangan hukuman';
  static const handSlapPunishmentSubtitle =
      'Hukuman putar roda untuk pemain dengan skor terendah';
  static const ludoPunishmentSubtitle =
      'Putar roda hukuman untuk pemain peringkat terakhir';
  static const punishmentReadyPrompt =
      'Ketuk roda atau tombol untuk memutar tantanganmu';

  // Status & Prompt Banner
  static const readyBadge = 'Siap diputar';
  static const spinningBadge = 'Berputar';
  static const resultBadge = 'Hasil putaran';
  static const readyPrompt = 'Ketuk roda atau tombol untuk mulai memutar';
  static const resultDialogTitle = 'Tantangan Terpilih!';
  static const spinAgainButton = 'Putar Lagi';
  static const closeButton = 'Tutup';
  static const needMoreItemsHint =
      'Tambahkan minimal 2 tantangan untuk memutar roda.';

  // Preset Picker Sheet
  static const presetSheetTitle = 'Pilih Sumber Tantangan';
  static const presetSectionLabel = 'Pilihan dari game';
  static const customSectionLabel = 'Kustom sesuka hati';
  static const customModeTitle = 'Tantangan Kustom';
  static const customModeSubtitle = 'Buat dan ubah sendiri daftar tantanganmu';
  static const editCustomButton = 'Kelola Kustom';

  // Built-in Preset Packs
  static const presetPartyTitle = 'Tantangan Pesta';
  static const presetPartySubtitle = 'Hukuman seru dan lucu untuk rame-rame';
  static const presetTodTitle = 'Truth or Dare Mini';
  static const presetTodSubtitle = 'Campuran jujur dan berani dalam satu roda';
  static const presetHangoutTitle = 'Nongkrong & Makan';
  static const presetHangoutSubtitle =
      'Biar roda yang menentukan siapa yang traktir';

  // Custom Editor Screen
  static const editorTitle = 'Atur Tantangan';
  static const editorSubtitle =
      'Pilih paket bawaan game atau buat roda kustom sesuka hatimu';
  static const modePresetTab = 'Paket Game';
  static const modeCustomTab = 'Kustom';
  static const addChallengeHeader = 'Tambah tantangan baru';
  static const addChallengeHint =
      'Tulis tantangan (misal: Nyanyi reff lagu favorit)';
  static const addChallengeButton = 'Tambah ke Roda';
  static const editChallengeDialogTitle = 'Ubah Tantangan';
  static const saveButton = 'Simpan';
  static const cancelButton = 'Batal';
  static const deleteButton = 'Hapus';
  static const customListHeader = 'Daftar tantangan kustom';
  static const emptyCustomList =
      'Belum ada tantangan kustom. Tambahkan di atas atau salin dari paket game.';
  static const copyFromPresetHeader = 'Salin cepat dari paket game';
  static const copiedPresetFeedback =
      'Tantangan dari paket berhasil disalin ke kustom.';
  static const resetCustomButton = 'Hapus Semua Kustom';
  static const resetCustomConfirmTitle = 'Hapus semua tantangan kustom?';
  static const resetCustomConfirmMessage =
      'Daftar tantangan kustommu akan dikosongkan.';
  static const useThisWheelButton = 'Gunakan Roda Ini';
  static const activePresetBadge = 'Aktif';

  // Validation & Feedback
  static const validationEmpty = 'Teks tantangan tidak boleh kosong';
  static const validationTooLong = 'Teks tantangan maksimal 60 karakter';
  static const validationDuplicate = 'Tantangan ini sudah ada di roda';
  static const validationMaxItems = 'Maksimal 12 tantangan dalam satu roda';
  static const addedSuccess = 'Tantangan berhasil ditambahkan';
  static const updatedSuccess = 'Tantangan berhasil diperbarui';

  // Dynamic helpers
  static String itemCountBadge(int count) => '$count tantangan';
  static String editItemSemanticLabel(String text) => 'Ubah tantangan $text';
  static String deleteItemSemanticLabel(String text) => 'Hapus tantangan $text';
  static String selectPresetSemanticLabel(String title, int count) =>
      'Pilih paket $title berisi $count tantangan';

  /// Daftar semua teks statis untuk diverifikasi dalam unit test no-emoji.
  static const List<String> all = [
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
}
