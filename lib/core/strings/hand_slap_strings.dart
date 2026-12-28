import 'app_locale.dart';

abstract final class HandSlapStrings {
  static String _t(String id, String en) => AppLocale.tr(id, en);

  static const title = 'Cat Paws';
  static String get setupSubtitle => _t(
    'Atur pemain, target poin & hukuman',
    'Set players, target points & penalty',
  );
  static String get playerCountLabel => _t('Jumlah pemain', 'Number of players');
  static String get targetPointsLabel => _t('Target poin', 'Target points');
  static String get startButton => _t('Mulai', 'Start');
  static String get mode2Players => _t('2 Pemain', '2 Players');
  static String get mode4Players => _t('4 Pemain', '4 Players');
  static String get waitingHint =>
      _t('Tunggu jaring hilang...', 'Wait for the web to clear...');
  static String get grabNowHint => _t('TANGKAP SEKARANG!', 'GRAB NOW!');
  static String get falseStartBadge => _t('BEKU 2d!', 'FROZEN 2s!');
  static String get roundWonBadge => _t('+1 POIN!', '+1 POINT!');
  static String get playAgain => _t('Main Lagi', 'Play Again');
  static String get backToHome => _t('Beranda', 'Home');
  static String get resetMatch => _t('Ulangi', 'Restart');

  // Result & Punishment
  static String get allPlayersScoreLabel =>
      _t('Skor semua pemain', 'All players scores');
  static String get punishmentTitle => _t('Hukuman', 'Penalty');
  static String get punishmentSubtitle => _t(
    'Hukuman untuk pemain dengan skor terendah',
    'Penalty for the lowest-scoring player',
  );
  static String punishmentRecipientsLabel(String names) =>
      _t('Penerima hukuman: $names', 'Penalty recipients: $names');
  static String get statusWinner => _t('Pemenang', 'Winner');
  static String get statusLowestScore =>
      _t('Skor terendah', 'Lowest score');
  static String get statusParticipant => _t('Peserta', 'Player');

  // Guide Drawer
  static String get howToPlaySectionTitle =>
      _t('Cara Bermain:', 'How to Play:');
  static String get rulesSectionTitle =>
      _t('Aturan Permainan:', 'Game Rules:');

  static String get howToPlayStep1 => _t(
    'Perhatikan ikan di area tengah yang sedang tertutup jaring laba-laba.',
    'Watch the fish in the center while it is covered by the spiderweb.',
  );
  static String get howToPlayStep2 => _t(
    'Saat jaring terbuka, segeralah berebut menekan tombol cakar masing-masing secepat mungkin.',
    'The moment the web disappears, tap your cat paw button as fast as you can.',
  );
  static String get howToPlayStep3 => _t(
    'Pemain tercepat yang menekan tombol akan berhasil menangkap ikan dan mendapatkan 1 poin.',
    'The fastest player to strike grabs the fish and scores 1 point.',
  );

  static List<String> get howToPlaySteps => [
    howToPlayStep1,
    howToPlayStep2,
    howToPlayStep3,
  ];

  static String get ruleItem1 => _t(
    'Menekan tombol saat jaring masih tertutup akan membuat cakar kepentok dan terkena penalti gerak lambat.',
    'Tapping while the web is still closed stuns your paw with a temporary freeze penalty.',
  );
  static String get ruleItem2 => _t(
    'Permainan berakhir saat ada pemain pertama yang berhasil mencapai target poin (5, 7, atau 10 poin).',
    'The match ends as soon as a player reaches the target score (5, 7, or 10 points).',
  );
  static String get ruleItem3 => _t(
    'Pemain dengan skor paling rendah di akhir permainan wajib menjalani tantangan hukuman yang sudah dipilih di awal.',
    'The player(s) with the lowest score at the end must complete the selected penalty challenge.',
  );

  static List<String> get ruleItems => [
    ruleItem1,
    ruleItem2,
    ruleItem3,
  ];

  // Dynamic helpers
  static String playerCountOption(int count) =>
      _t('$count Pemain', '$count Players');
  static String selectPlayerCountSemantic(int count) =>
      _t('Pilih $count pemain', 'Select $count players');
  static String targetPointsOption(int points) =>
      _t('$points Poin', '$points Pts');
  static String targetPointsSemantic(int points) =>
      _t('Target $points poin', 'Target $points points');
  static String playerLabel(int number) => 'P$number';
  static String playerFullName(int number) =>
      _t('Pemain $number', 'Player $number');
  static String winnerTitle(int number) =>
      _t('Pemain $number Menang!', 'Player $number Wins!');
  static String winnerSubtitle(int score) => _t(
    'Berhasil mengumpulkan $score ikan lebih dulu.',
    'First to catch $score fish!',
  );
  static String playerScoreChip(int playerNumber, int score) => _t(
    '${playerFullName(playerNumber)} ($score poin)',
    '${playerFullName(playerNumber)} ($score ${score == 1 ? 'pt' : 'pts'})',
  );
  static String scoreProgressBadge(int score, int targetScore) =>
      _t('$score / $targetScore Poin', '$score / $targetScore Pts');
  static String playerButtonSemantic(int playerNum, int score, int targetScore) =>
      _t(
        '${playerFullName(playerNum)}, skor $score dari $targetScore',
        '${playerFullName(playerNum)}, score $score of $targetScore',
      );

  static List<String> get allCurrent => [
    title,
    setupSubtitle,
    playerCountLabel,
    targetPointsLabel,
    startButton,
    mode2Players,
    mode4Players,
    waitingHint,
    grabNowHint,
    falseStartBadge,
    roundWonBadge,
    playAgain,
    backToHome,
    resetMatch,
    allPlayersScoreLabel,
    punishmentTitle,
    punishmentSubtitle,
    statusWinner,
    statusLowestScore,
    statusParticipant,
    howToPlaySectionTitle,
    rulesSectionTitle,
    howToPlayStep1,
    howToPlayStep2,
    howToPlayStep3,
    ruleItem1,
    ruleItem2,
    ruleItem3,
  ];

  static List<String> get all => allCurrent;
}
