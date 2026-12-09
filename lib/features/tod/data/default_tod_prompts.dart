import '../models/tod_card.dart';

const List<TodPrompt> defaultTodPrompts = [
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
