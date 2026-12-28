import '../../../core/strings/app_locale.dart';
import '../models/tod_card.dart';

const List<TodPrompt> defaultTodPromptsId = [
  // Paket Santai (Mudah) - 5 Truths & 5 Dares
  TodPrompt(
    type: TodType.truth,
    text: 'Apa makanan yang semua orang suka tapi diam-diam kamu kurang suka?',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'Apa kebiasaan unik yang sering kamu lakukan saat sendirian di rumah?',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'Lagu apa yang paling sering kamu putar berulang-ulang minggu ini?',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'Apa bakat terpendam yang jarang diketahui teman-temanmu di sini?',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.truth,
    text:
        'Jika kamu bisa menghapus satu tren makanan dari dunia, makanan apa yang kamu pilih?',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Lakukan gerakan robot sambil memperkenalkan diri secara resmi kepada semua pemain!',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Baca teks kartu ini keras-keras dengan nada seperti pembaca berita televisi!',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.dare,
    text: 'Tirukan ekspresi 3 hewan berbeda pilihan teman-temanmu tanpa suara!',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Gunakan tangan non-dominanmu untuk menggambar hewan di udara dan biarkan teman menebaknya!',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.dare,
    text: 'Buat pantun spontan 2 baris tentang suasana kumpul hari ini!',
    difficulty: TodDifficulty.easy,
  ),

  // Paket Seru (Sedang) - 5 Truths & 5 Dares
  TodPrompt(
    type: TodType.truth,
    text: 'Apa kebohongan paling konyol yang pernah kamu katakan waktu kecil?',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'Apa hal paling impulsif yang pernah kamu beli tahun ini?',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'Apa ketakutan masa kecil yang diam-diam masih ada sampai sekarang?',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.truth,
    text:
        'Kapan terakhir kali kamu pura-pura mengerti pembicaraan padahal sebenarnya bingung?',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'Apa alasan paling kreatif yang pernah kamu pakai saat datang terlambat?',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Lakukan 10 kali jumping jack sambil menghitung dengan suara penyiar olahraga!',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Nyanyikan lagu anak-anak pilihan teman di sebelahmu dengan gaya penyanyi rock!',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Peragakan iklan produk fiktif menggunakan benda terdekat di sebelahmu selama 30 detik!',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Berjalanlah mengelilingi kelompok dengan gaya peragawan busana profesional!',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Ceritakan kegiatanmu pagi tadi dalam waktu 20 detik seperti komentator sepak bola!',
    difficulty: TodDifficulty.medium,
  ),

  // Paket Ekstrem (Sulit) - 5 Truths & 5 Dares
  TodPrompt(
    type: TodType.truth,
    text:
        'Siapa orang di ruangan ini yang pertama kali menarik perhatianmu saat pertama kenal, dan kenapa?',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'Siapa orang terakhir yang kamu cari di media sosial hari ini?',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'Kapan terakhir kali kamu salah kirim pesan ke orang yang salah?',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.truth,
    text:
        'Jika harus bertukar kehidupan dengan satu pemain di sini selama sehari, siapa yang kamu pilih?',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.truth,
    text:
        'Apa kesan pertamamu terhadap pemain di sebelah kananmu saat pertama kali bertemu?',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Tirukan gaya bicara salah satu pemain di sini sampai yang lain berhasil menebak siapa!',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.dare,
    text: 'Bicaralah tanpa menggunakan huruf R selama 1 menit ke depan!',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Tahan ekspresi wajah datar selama 20 detik sementara pemain lain mencoba membuatmu tertawa!',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Ucapkan 3 kalimat pujian berima untuk pemain di sebelah kanan dan kirimu!',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Buat suara efek dramatis setiap kali pemain di sebelah kirimu berbicara selama 1 menit!',
    difficulty: TodDifficulty.hard,
  ),
];

const List<TodPrompt> defaultTodPromptsEn = [
  // Chill Pack (Easy) - 5 Truths & 5 Dares
  TodPrompt(
    type: TodType.truth,
    text: 'What is a popular food that everyone loves, but you secretly dislike?',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'What is a quirky habit you always do when you are home alone?',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'Which song have you played on repeat the most this week?',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'What hidden talent do you have that most people here do not know about?',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.truth,
    text:
        'If you could erase one food trend from the world forever, which one would you pick?',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Do a robot dance while formally introducing yourself to every player!',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Read this card out loud in your most serious breaking-news anchor voice!',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Silently mimic the facial expressions of 3 animals chosen by the group!',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Use your non-dominant hand to draw an animal in the air until someone guesses it!',
    difficulty: TodDifficulty.easy,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Make up a spontaneous two-line rhyme about today\'s hangout vibe!',
    difficulty: TodDifficulty.easy,
  ),

  // Party Pack (Medium) - 5 Truths & 5 Dares
  TodPrompt(
    type: TodType.truth,
    text: 'What is the silliest lie you ever told or believed as a kid?',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'What is the most impulsive thing you have bought this year?',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'What childhood fear do you secretly still have to this day?',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.truth,
    text:
        'When was the last time you nodded along to a conversation while having zero clue what it meant?',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'What is the most creative excuse you have ever used for showing up late?',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Do 10 jumping jacks while counting them out like an excited sports announcer!',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Sing a classic nursery rhyme chosen by the player next to you like a rock star!',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Pitch a dramatic 30-second TV commercial using the closest object next to you!',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Strut around the group like a high-fashion runway model and strike a pose!',
    difficulty: TodDifficulty.medium,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Narrate everything you did this morning in 20 seconds like a live soccer commentator!',
    difficulty: TodDifficulty.medium,
  ),

  // Extreme Pack (Hard) - 5 Truths & 5 Dares
  TodPrompt(
    type: TodType.truth,
    text:
        'Who in this room caught your attention first when you met them, and why?',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'Who was the last person you looked up on social media today?',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.truth,
    text: 'When was the last time you sent a text to the wrong person, and what did it say?',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.truth,
    text:
        'If you had to swap lives with one player here for a full day, who would you choose?',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.truth,
    text:
        'What was your honest first impression of the player sitting to your right?',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Impersonate one player in this group until everyone else guesses who it is!',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.dare,
    text: 'Speak without using the letter S for the next 1 minute!',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Keep a completely straight poker face for 20 seconds while everyone tries to make you laugh!',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Deliver 3 rhyming compliments to the players on your left and right!',
    difficulty: TodDifficulty.hard,
  ),
  TodPrompt(
    type: TodType.dare,
    text:
        'Make dramatic movie sound effects every time the player to your left speaks for 1 minute!',
    difficulty: TodDifficulty.hard,
  ),
];

List<TodPrompt> get defaultTodPrompts =>
    AppLocale.isEnglish ? defaultTodPromptsEn : defaultTodPromptsId;
