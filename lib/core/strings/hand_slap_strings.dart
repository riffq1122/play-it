abstract final class HandSlapStrings {
  static const title = 'Hand Slap';
  static const mode2Players = '2 Pemain';
  static const mode4Players = '4 Pemain';
  static const waitingHint = 'Tunggu jaring hilang...';
  static const grabNowHint = 'TANGKAP SEKARANG!';
  static const falseStartBadge = 'BEKU 2d!';
  static const roundWonBadge = '+1 POIN!';
  static const playAgain = 'Main Lagi';
  static const backToHome = 'Beranda';
  static const resetMatch = 'Ulangi';

  static String playerLabel(int number) => 'P$number';
  static String playerFullName(int number) => 'Pemain $number';
  static String winnerTitle(int number) => 'Pemain $number Menang!';
  static String winnerSubtitle(int score) =>
      'Berhasil mengumpulkan $score ikan lebih dulu.';

  static const List<String> all = [
    title,
    mode2Players,
    mode4Players,
    waitingHint,
    grabNowHint,
    falseStartBadge,
    roundWonBadge,
    playAgain,
    backToHome,
    resetMatch,
  ];
}

