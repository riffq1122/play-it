import 'app_locale.dart';
import 'barricade_strings.dart';
import 'hand_slap_strings.dart';
import 'impostor_strings.dart';
import 'ludo_strings.dart';
import 'spin_wheel_strings.dart';
import 'tod_strings.dart';

abstract final class AppStrings {
  static String _t(String id, String en) => AppLocale.tr(id, en);

  // App Info & Header
  static const appName = 'PLAYiT';
  static const appSubtitle = 'Clay Party Edition';
  static const statusBadge = 'Party on';
  static String get menuTitle => _t('Menu PLAYiT', 'PLAYiT Menu');
  static String get openMenuSemanticLabel => _t('Buka menu', 'Open menu');

  // Splash & Asset Preloader
  static String get splashPreparingAnimations =>
      _t('Menyiapkan animasi...', 'Preparing animations...');
  static String get splashPreparingAssets =>
      _t('Menyiapkan aset...', 'Preparing assets...');
  static String get splashLoadingCards =>
      _t('Memuat kartu & grafis...', 'Loading cards & graphics...');
  static String get splashLoadingArena =>
      _t('Memuat arena & karakter...', 'Loading arena & characters...');
  static String get splashReadyToPlay =>
      _t('Siap dimainkan!', 'Ready to play!');

  // Language Switcher (Header & Settings)
  static String get languageTitle => _t('Bahasa aplikasi', 'App language');
  static String get languageSubtitle => _t(
    'Ganti bahasa antarmuka dan konten permainan',
    'Switch interface and game content language',
  );
  static String get languageIndLabel => 'Bahasa Indonesia';
  static String get languageEngLabel => 'English';
  static String switchLanguageSemanticLabel(AppLanguage current) => _t(
    'Bahasa saat ini ${current.displayName}, ketuk untuk ganti bahasa',
    'Current language ${current.displayName}, tap to switch language',
  );
  static String selectLanguageSemanticLabel(AppLanguage target) => _t(
    'Pilih bahasa ${target.displayName}',
    'Select ${target.displayName} language',
  );

  // Hero Section
  static String get featuredBadge => _t('Game unggulan', 'Featured game');
  static String get featuredTitle => _t('Mainkan Ludo', 'Play Ludo');
  static String get playNow => _t('Main sekarang', 'Play now');

  // Sections
  static String get chooseGame => _t('Pilih permainan', 'Choose a game');
  static String get challenges => _t('Tantangan', 'Challenges');
  static String get wordBankSection => _t('Bank kata', 'Word bank');

  // Game Titles & Subtitles
  static const ludo = 'Ludo';
  static String get ludoSubtitle => _t('2-4 pemain', '2-4 players');

  static const barricade = 'Barricade';
  static String get barricadeSubtitle => _t('2-4 pemain', '2-4 players');

  static const handSlap = 'Cat Paws';
  static String get handSlapSubtitle => _t('2-4 pemain', '2-4 players');

  static const impostor = 'Impostor';
  static String get impostorSubtitle => _t('3-12 pemain', '3-12 players');

  // Challenge Titles & Subtitles
  static const spinWheel = 'Spin Wheel';
  static String get spinWheelSubtitle => _t('Putar roda', 'Spin the wheel');

  static const truthOrDare = 'Truth or Dare';
  static String get truthOrDareSubtitle => _t('Tarik kartu', 'Draw a card');

  // Word Bank Card on Home / Hub
  static String get wordBankTitle =>
      _t('Bank Kata Impostor', 'Impostor Word Bank');
  static String get wordBankSubtitle =>
      _t('Tambah pasangan kata buatanmu', 'Add your own custom word pairs');
  static String wordBankCountChip(int count) => _t(
    '$count pasangan kata',
    '$count ${count == 1 ? 'word pair' : 'word pairs'}',
  );

  // Bottom Dock Navigation
  static String get navWordBankSemanticLabel =>
      _t('Buka Bank Kata', 'Open Word Bank');
  static String get navHomeSemanticLabel => _t('Buka Beranda', 'Open Home');
  static String get navSettingsSemanticLabel =>
      _t('Buka Pengaturan', 'Open Settings');

  // Bank Kata Hub Page
  static String get bankHubTitle => _t('Bank Kata', 'Word Bank');
  static String get bankHubSubtitle => _t(
    'Kelola kata dan kartu permainan buatanmu',
    'Manage your custom game words and cards',
  );
  static String get bankCollectionLabel =>
      _t('Koleksi bank', 'Bank collection');
  static String todBankCountChip(int count) =>
      _t('$count kartu', '$count ${count == 1 ? 'card' : 'cards'}');
  static String get localNoteTitle => _t('Catatan lokal', 'Local storage note');
  static String get localNoteBody => _t(
    'Kata dan kartu buatanmu tersimpan di perangkat ini dan siap dipakai saat bermain offline.',
    'Your custom words and cards are saved on this device and ready for offline play.',
  );

  // Settings Page
  static String get settingsTitle => _t('Pengaturan', 'Settings');
  static String get settingsSubtitle =>
      _t('Sesuaikan kenyamanan bermain', 'Customize your play experience');
  static String get playPreferencesLabel =>
      _t('Preferensi bermain', 'Play preferences');
  static String get aboutAppLabel => _t('Tentang aplikasi', 'About app');
  static String get hapticsTitle => _t('Getaran taktil', 'Haptic vibration');
  static String get hapticsSubtitle =>
      _t('Getaran halus saat menekan kartu', 'Subtle vibration when tapping');
  static String get hapticsSemanticLabel =>
      _t('Getaran taktil', 'Haptic vibration');
  static String get soundTitle => _t('Efek suara', 'Sound effects');
  static String get soundSubtitle =>
      _t('Suara umpan balik selama permainan', 'Audio feedback during gameplay');
  static String get soundSemanticLabel => _t('Efek suara', 'Sound effects');
  static String get reduceMotionTitle =>
      _t('Kurangi animasi', 'Reduce motion');
  static String get reduceMotionSubtitle => _t(
    'Matikan efek memantul untuk kenyamanan visual',
    'Disable bounce animations for visual comfort',
  );
  static String get reduceMotionSemanticLabel =>
      _t('Kurangi animasi', 'Reduce motion');
  static String get resetCustomDataTitle =>
      _t('Reset data kustom', 'Reset custom data');
  static String get resetCustomDataSubtitle => _t(
    'Kembalikan bank kata dan kartu ke bawaan',
    'Restore word bank and cards to defaults',
  );
  static String get resetCustomDataSemanticLabel =>
      _t('Reset data kustom', 'Reset custom data');
  static String get resetDialogTitle =>
      _t('Reset data kustom?', 'Reset custom data?');
  static String get resetDialogMessage => _t(
    'Semua pasangan kata dan kartu Truth or Dare buatanmu akan dihapus.',
    'All your custom word pairs, Truth or Dare cards, and wheel items will be removed.',
  );
  static String get resetCancelButton => _t('Batal', 'Cancel');
  static String get resetConfirmButton => 'Reset';
  static String get resetSuccessSnackbar => _t(
    'Data kustom berhasil dikembalikan ke bawaan.',
    'Custom data has been restored to defaults.',
  );
  static String get appInfoSubtitle =>
      _t('Permainan pesta offline', 'Offline party games');
  static const appVersionBadge = 'v1.0.0';

  // Common & Placeholder
  static String get comingSoon => _t('Segera hadir', 'Coming soon');
  static String get backToHome => _t('Kembali ke Beranda', 'Back to Home');

  // Accessibility / Semantics
  static const statusSemanticLabel = 'Status: Party on';
  static String get featuredHeroSemanticLabel => _t(
    'Mainkan Ludo, game unggulan, tombol',
    'Play Ludo, featured game, button',
  );
  static String get ludoSemanticLabel =>
      _t('Ludo, 2 sampai 4 pemain, tombol', 'Ludo, 2 to 4 players, button');
  static String get barricadeSemanticLabel => _t(
    'Barricade, 2 sampai 4 pemain, tombol',
    'Barricade, 2 to 4 players, button',
  );
  static String get handSlapSemanticLabel => _t(
    'Cat Paws, 2 sampai 4 pemain, tombol',
    'Cat Paws, 2 to 4 players, button',
  );
  static String get impostorSemanticLabel => _t(
    'Impostor, 3 sampai 12 pemain, tombol',
    'Impostor, 3 to 12 players, button',
  );
  static String get spinWheelSemanticLabel => _t(
    'Spin Wheel, putar roda, tombol',
    'Spin Wheel, spin the wheel, button',
  );
  static String get truthOrDareSemanticLabel => _t(
    'Truth or Dare, tarik kartu, tombol',
    'Truth or Dare, draw a card, button',
  );
  static String get wordBankSemanticLabel => _t(
    'Bank Kata Impostor, kelola pasangan kata rahasia',
    'Impostor Word Bank, manage secret word pairs',
  );

  static List<String> _collectCurrentLocale() => [
    appName,
    appSubtitle,
    statusBadge,
    menuTitle,
    openMenuSemanticLabel,
    splashPreparingAnimations,
    splashPreparingAssets,
    splashLoadingCards,
    splashLoadingArena,
    splashReadyToPlay,
    languageTitle,
    languageSubtitle,
    languageIndLabel,
    languageEngLabel,
    featuredBadge,
    featuredTitle,
    playNow,
    chooseGame,
    challenges,
    wordBankSection,
    ludo,
    ludoSubtitle,
    barricade,
    barricadeSubtitle,
    handSlap,
    handSlapSubtitle,
    impostor,
    impostorSubtitle,
    spinWheel,
    spinWheelSubtitle,
    truthOrDare,
    truthOrDareSubtitle,
    wordBankTitle,
    wordBankSubtitle,
    comingSoon,
    backToHome,
    statusSemanticLabel,
    featuredHeroSemanticLabel,
    ludoSemanticLabel,
    barricadeSemanticLabel,
    handSlapSemanticLabel,
    impostorSemanticLabel,
    spinWheelSemanticLabel,
    truthOrDareSemanticLabel,
    wordBankSemanticLabel,
    navWordBankSemanticLabel,
    navHomeSemanticLabel,
    navSettingsSemanticLabel,
    bankHubTitle,
    bankHubSubtitle,
    bankCollectionLabel,
    localNoteTitle,
    localNoteBody,
    settingsTitle,
    settingsSubtitle,
    playPreferencesLabel,
    aboutAppLabel,
    hapticsTitle,
    hapticsSubtitle,
    hapticsSemanticLabel,
    soundTitle,
    soundSubtitle,
    soundSemanticLabel,
    reduceMotionTitle,
    reduceMotionSubtitle,
    reduceMotionSemanticLabel,
    resetCustomDataTitle,
    resetCustomDataSubtitle,
    resetCustomDataSemanticLabel,
    resetDialogTitle,
    resetDialogMessage,
    resetCancelButton,
    resetConfirmButton,
    resetSuccessSnackbar,
    appInfoSubtitle,
    appVersionBadge,
    ...ImpostorStrings.allCurrent,
    ...TodStrings.allCurrent,
    ...HandSlapStrings.allCurrent,
    ...SpinWheelStrings.allCurrent,
    ...LudoStrings.allCurrent,
    ...BarricadeStrings.allCurrent,
  ];

  /// Daftar semua teks (Bahasa Indonesia & Bahasa Inggris) untuk diverifikasi dalam unit test no-emoji.
  static List<String> get all {
    final prev = AppLocale.current;
    try {
      AppLocale.setLanguage(AppLanguage.id);
      final idList = _collectCurrentLocale();
      AppLocale.setLanguage(AppLanguage.en);
      final enList = _collectCurrentLocale();
      return [...idList, ...enList];
    } finally {
      AppLocale.setLanguage(prev);
    }
  }
}
