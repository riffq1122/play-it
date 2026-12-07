import 'hand_slap_strings.dart';
import 'impostor_strings.dart';
import 'ludo_strings.dart';
import 'spin_wheel_strings.dart';
import 'tod_strings.dart';

abstract final class AppStrings {
  // App Info & Header
  static const appName = 'PLAYiT';
  static const appSubtitle = 'Clay Party Edition';
  static const statusBadge = 'Party on';
  static const menuTitle = 'Menu PLAYiT';
  static const openMenuSemanticLabel = 'Buka menu';

  // Hero Section
  static const featuredBadge = 'Game unggulan';
  static const featuredTitle = 'Mainkan Ludo';
  static const playNow = 'Main sekarang';

  // Sections
  static const chooseGame = 'Pilih permainan';
  static const challenges = 'Tantangan';
  static const wordBankSection = 'Bank kata';

  // Game Titles & Subtitles
  static const ludo = 'Ludo';
  static const ludoSubtitle = '2-4 pemain';

  static const barricade = 'Barricade';
  static const barricadeSubtitle = '2-4 pemain';

  static const handSlap = 'Hand Slap';
  static const handSlapSubtitle = '2-4 pemain';

  static const impostor = 'Impostor';
  static const impostorSubtitle = '3-12 pemain';

  // Challenge Titles & Subtitles
  static const spinWheel = 'Spin Wheel';
  static const spinWheelSubtitle = 'Putar roda';

  static const truthOrDare = 'Truth or Dare';
  static const truthOrDareSubtitle = 'Tarik kartu';

  // Word Bank Card on Home
  static const wordBankTitle = 'Bank Kata Impostor';
  static const wordBankSubtitle = 'Tambah pasangan kata buatanmu';
  static String wordBankCountChip(int count) => '$count pasangan kata';

  // Bottom Dock Navigation
  static const navWordBankSemanticLabel = 'Buka Bank Kata';
  static const navHomeSemanticLabel = 'Buka Beranda';
  static const navSettingsSemanticLabel = 'Buka Pengaturan';

  // Bank Kata Hub Page
  static const bankHubTitle = 'Bank Kata';
  static const bankHubSubtitle = 'Kelola kata dan kartu permainan buatanmu';
  static const bankCollectionLabel = 'Koleksi bank';
  static String todBankCountChip(int count) => '$count kartu';
  static const localNoteTitle = 'Catatan lokal';
  static const localNoteBody =
      'Kata dan kartu buatanmu tersimpan di perangkat ini dan siap dipakai saat bermain offline.';

  // Settings Page
  static const settingsTitle = 'Pengaturan';
  static const settingsSubtitle = 'Sesuaikan kenyamanan bermain';
  static const playPreferencesLabel = 'Preferensi bermain';
  static const aboutAppLabel = 'Tentang aplikasi';
  static const hapticsTitle = 'Getaran taktil';
  static const hapticsSubtitle = 'Getaran halus saat menekan kartu';
  static const hapticsSemanticLabel = 'Getaran taktil';
  static const soundTitle = 'Efek suara';
  static const soundSubtitle = 'Suara umpan balik selama permainan';
  static const soundSemanticLabel = 'Efek suara';
  static const reduceMotionTitle = 'Kurangi animasi';
  static const reduceMotionSubtitle =
      'Matikan efek memantul untuk kenyamanan visual';
  static const reduceMotionSemanticLabel = 'Kurangi animasi';
  static const resetCustomDataTitle = 'Reset data kustom';
  static const resetCustomDataSubtitle =
      'Kembalikan bank kata dan kartu ke bawaan';
  static const resetCustomDataSemanticLabel = 'Reset data kustom';
  static const resetDialogTitle = 'Reset data kustom?';
  static const resetDialogMessage =
      'Semua pasangan kata dan kartu Truth or Dare buatanmu akan dihapus.';
  static const resetCancelButton = 'Batal';
  static const resetConfirmButton = 'Reset';
  static const resetSuccessSnackbar =
      'Data kustom berhasil dikembalikan ke bawaan.';
  static const appInfoSubtitle = 'Permainan pesta offline';
  static const appVersionBadge = 'v1.0.0';

  // Common & Placeholder
  static const comingSoon = 'Segera hadir';
  static const backToHome = 'Kembali ke Beranda';

  // Accessibility / Semantics
  static const statusSemanticLabel = 'Status: Party on';
  static const featuredHeroSemanticLabel =
      'Mainkan Ludo, game unggulan, tombol';
  static const ludoSemanticLabel = 'Ludo, 2 sampai 4 pemain, tombol';
  static const barricadeSemanticLabel = 'Barricade, 2 sampai 4 pemain, tombol';
  static const handSlapSemanticLabel = 'Hand Slap, 2 sampai 4 pemain, tombol';
  static const impostorSemanticLabel = 'Impostor, 3 sampai 12 pemain, tombol';
  static const spinWheelSemanticLabel = 'Spin Wheel, putar roda, tombol';
  static const truthOrDareSemanticLabel = 'Truth or Dare, tarik kartu, tombol';
  static const wordBankSemanticLabel =
      'Bank Kata Impostor, kelola pasangan kata rahasia';

  /// Daftar semua teks untuk diverifikasi dalam unit test no-emoji
  static const List<String> all = [
    appName,
    appSubtitle,
    statusBadge,
    menuTitle,
    openMenuSemanticLabel,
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
    ...ImpostorStrings.all,
    ...TodStrings.all,
    ...HandSlapStrings.all,
    ...SpinWheelStrings.all,
    ...LudoStrings.all,
  ];
}
