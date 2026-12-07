import 'hand_slap_strings.dart';
import 'impostor_strings.dart';
import 'ludo_strings.dart';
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
    ...ImpostorStrings.all,
    ...TodStrings.all,
    ...HandSlapStrings.all,
    ...LudoStrings.all,
  ];
}
