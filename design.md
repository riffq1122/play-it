# PLAYiT — Design System (Clay Party Edition)

Dokumen ini adalah **sumber kebenaran desain** untuk PLAYiT, diturunkan dari implementasi
Home Screen (`lib/features/home/`). Setiap layar/komponen baru **wajib** mengikuti aturan di
sini agar tampilan tetap konsisten, rapi, dan aksesibel.

> Aturan emas: **Jangan hardcode nilai visual.** Semua warna, ukuran teks, spacing, radius,
> durasi, dan teks harus diambil dari token di `lib/theme/` dan `lib/core/strings/`.

---

## Daftar Isi

1. [Prinsip Desain](#1-prinsip-desain)
2. [Struktur File](#2-struktur-file)
3. [Warna](#3-warna)
4. [Tipografi](#4-tipografi)
5. [Spacing](#5-spacing)
6. [Radius](#6-radius)
7. [Elevasi & Bayangan (Clay Depth)](#7-elevasi--bayangan-clay-depth)
8. [Ukuran & Layout](#8-ukuran--layout)
9. [Motion & Animasi](#9-motion--animasi)
10. [Komponen Dasar (Clay Widgets)](#10-komponen-dasar-clay-widgets)
11. [Anatomi Home Screen](#11-anatomi-home-screen)
12. [Pola Kartu](#12-pola-kartu)
13. [Konten & Copywriting](#13-konten--copywriting)
14. [Aksesibilitas](#14-aksesibilitas)
15. [Do & Don't](#15-do--dont)
16. [Checklist Sebelum Merge](#16-checklist-sebelum-merge)
17. [Catatan Inkonsistensi / Design Debt](#17-catatan-inkonsistensi--design-debt)

---

## 1. Prinsip Desain

| Prinsip | Penjelasan |
| --- | --- |
| **Matte Clay** | Permukaan terlihat seperti tanah liat matte yang tebal: tanpa glare/highlight putih di atas, dengan bayangan bawah yang tegas dan "bibir" (rim) gelap di tepi bawah. |
| **Pastel & Ceria** | Permukaan memakai warna pastel lembut (`*Light`/`*Mid`), aksen memakai warna pekat (`*Deep`). |
| **Bulat & Ramah** | Semua sudut membulat (min. 16dp). Tidak ada sudut tajam. Ikon selalu varian `_rounded`. |
| **Taktil** | Setiap elemen yang bisa ditekan memberi respons: skala turun, sedikit turun ke bawah, dan haptic ringan. |
| **Konten Terpusat** | Konten dibatasi lebar maksimum 480dp dan diletakkan di tengah — nyaman di HP maupun tablet. |
| **Aksesibel Secara Default** | Target sentuh ≥ 48dp, mendukung text scaling, menghormati *reduce motion*, label semantik jelas. |

---

## 2. Struktur File

```
lib/
├── theme/
│   ├── app_theme.dart         # ThemeData (Material 3) + registrasi ClayColors
│   ├── clay_colors.dart       # Palet warna, gradien, token light mode, context.clay
│   ├── clay_text.dart         # Skala tipografi (ClayText)
│   ├── clay_tokens.dart       # ClayRadius, ClaySpace, ClayDurations, ClaySize
│   └── clay_shadows.dart      # ClayElevation (raised / pressed)
├── widgets/clay/              # Komponen dasar reusable (ClaySurface, ClayPressable, ...)
├── core/strings/app_strings.dart  # SEMUA teks UI & label semantik
├── core/routes/app_routes.dart    # Nama route + transisi halaman
└── features/<fitur>/          # Layar & widget spesifik fitur
```

**Aturan:**
- Widget yang dipakai > 1 fitur → pindahkan ke `lib/widgets/clay/`.
- Widget khusus satu fitur → simpan di `lib/features/<fitur>/`.
- Satu file = satu komponen utama (+ data class & widget privat pendukungnya).

---

## 3. Warna

Akses token adaptif lewat `context.clay` dan konstanta statis lewat `ClayColors.*`.

```dart
final c = context.clay;          // token yang bergantung tema
Text('...', style: ClayText.title.copyWith(color: c.ink));
ClaySurface(color: ClayColors.lavenderDeep, ...);  // konstanta palet
```

### 3.1 Token Netral (Light Mode) — `context.clay`

| Token | Hex | Kegunaan |
| --- | --- | --- |
| `background` | `#F7F9FC` | Latar `Scaffold` semua layar |
| `surface` | `#FFFFFF` | Permukaan kartu netral |
| `surfaceRaised` | `#FFFFFF` | Permukaan terangkat |
| `well` | `#E9EFF8` | Area cekung (input, slot, track) |
| `ink` | `#141B41` | Teks utama — **default untuk semua teks di atas pastel** |
| `secondaryText` | `#3E4C7A` | Subjudul, caption, teks pendukung |
| `border` | `#081140` @ 9% | Garis tipis / divider |
| `shadow` | `#141B41` @ 24% | Basis bayangan luar |
| `innerHighlight` | transparan | Sengaja dimatikan (tanpa glare) |
| `innerShade` | `#081140` @ 16% | Rim bawah 3D clay |

### 3.2 Warna Brand

| Token | Hex | Kegunaan |
| --- | --- | --- |
| `ClayColors.primary` | `#F9B949` | Golden Amber — tombol primer (dengan teks `navy`) |
| `ClayColors.royal` | `#084594` | Logo app / aksen brand |
| `ClayColors.sky` | `#4B83DB` | Aksen biru, Player 1 |
| `ClayColors.indigo` | `#101A5A` | Aksen gelap |
| `ClayColors.navy` | `#081140` | Teks di atas `primary`/`white`, basis warna bayangan |
| `ClayColors.white` | `#FFFFFF` | Badge, kotak dalam, ikon di atas warna `*Deep` |

### 3.3 Palet Pastel Clay

Setiap keluarga punya 3 tingkat dengan peran tetap:

| Keluarga | `Light` (surface) | `Mid` (surface bawah gradien) | `Deep` (aksen/ikon/bayangan) |
| --- | --- | --- | --- |
| Coral | `#FFC2C7` | `#FFB3BA` | `#E86F68` |
| Amber / Peach | `#FFDFC2` | `#FCD2AF` | `#E58A4E` |
| Sky | `#BDE0FE` | `#AAD6FC` | `#4A8FE7` |
| Mint | `#B2DFDB` | `#9EDBD0` | `#38A88E` |
| Lavender | `#D0C4FC` | `#C3B5FA` | `#6B5AE0` |
| Butter (`violet*`) | `#FFF0B8` | `#FCE69C` | `#D99B26` |

**Aturan pemakaian:**
- `Light`/`Mid` → **hanya untuk latar permukaan** (melalui gradien). Teks di atasnya selalu `c.ink`.
- `Deep` → untuk `ClaySphere`, `shadowColor`, ikon, dan tombol kecil.
- **Jangan** menaruh teks body putih di atas warna `Deep` kecuali kontrasnya sudah dicek ≥ 4.5:1
  (lihat [§14](#14-aksesibilitas)).

### 3.4 Gradien Kartu

Semua gradien memakai pola yang sama — **wajib diikuti bila membuat gradien baru**:

```dart
static const xxxGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [<tint lebih terang dari Light>, xxxLight, xxxMid],
  stops: [0.0, 0.5, 1.0],
);
```

| Gradien | Warna dasar | Dipakai di |
| --- | --- | --- |
| `heroGradient` | Lavender | Featured card (hero) |
| `spinWheelGradient` | Lavender | Challenge: Spin Wheel |
| `todGradient` | Butter | Challenge: Truth or Dare |
| `handSlapGradient` | Peach | Game card: **Ludo** |
| `impostorGradient` | Coral | Game card: **Barricade** |
| `barricadeGradient` | Mint | Game card: **Hand Slap** |
| `ludoGradient` | Sky | Game card: **Impostor** |

> [!NOTE]
> Nama gradien game tidak sesuai dengan game yang memakainya (lihat [§17](#17-catatan-inkonsistensi--design-debt)).
> Saat memilih gradien, **lihat warna dasarnya, bukan namanya**.

### 3.5 Pemetaan Warna per Game / Fitur

Setiap game punya identitas warna tetap. Gunakan pasangan yang sama di Home, placeholder,
dan layar game-nya.

| Fitur | Ikon | Surface (gradien) | Aksen (`Deep`) |
| --- | --- | --- | --- |
| Featured (Ludo) | — | Lavender (`heroGradient`) | `lavenderDeep` + tombol `coralDeep` |
| Ludo | `casino_rounded` | Peach | `skyDeep` |
| Barricade | `shield_rounded` | Coral | `mintDeep` |
| Hand Slap | `back_hand_rounded` | Mint | `amberDeep` |
| Impostor | `person_search_rounded` | Sky | `coralDeep` |
| Spin Wheel | `donut_large_rounded` | Lavender | `lavenderDeep` |
| Truth or Dare | `style_rounded` | Butter | `violetDeep` |

> Pola **Game card**: surface dan aksen dari keluarga **berbeda** (komplementer) agar sphere menonjol.
> Pola **Challenge card**: surface dan aksen dari keluarga **sama** (monokrom).

### 3.6 Warna Pemain

| Pemain | Token | Hex |
| --- | --- | --- |
| Player 1 | `ClayColors.player1` (= `sky`) | `#4B83DB` |
| Player 2 | `ClayColors.player2` (= `primary`) | `#F9B949` |
| Player 3 | `ClayColors.player3` (= `red`) | `#E5484D` |
| Player 4 | `ClayColors.player4` (= `green`) | `#2FA36B` |

Gunakan `ClayColors.players[i]` untuk iterasi. Jangan memakai warna pemain sebagai satu-satunya
pembeda informasi — selalu sertakan nama/nomor/ikon pemain.

---

## 4. Tipografi

Dua keluarga font:
- **Fredoka** — display: judul, tombol, label, badge (juga font default `ThemeData`).
- **Nunito** — body: caption & teks pendukung.

| Token `ClayText` | Font | Size | Weight | Line height | Letter spacing | Kegunaan |
| --- | --- | --- | --- | --- | --- | --- |
| `headline` | Fredoka | 24 | 700 | 1.2 | -0.3 | Nama app, judul hero, judul layar |
| `title` | Fredoka | 18 | 700 | 1.3 | 0 | Judul section (`SectionTitle`) |
| `cardTitle` | Fredoka | 16 | 700 | 1.3 | 0 | Judul kartu game |
| `cardTitleSm` | Fredoka | 14 | 700 | 1.3 | 0 | Judul kartu kecil (challenge) |
| `buttonLg` | Fredoka | 16 | 700 | 1.2 | 0.2 | Tombol besar |
| `button` | Fredoka | 14 | 600 | 1.2 | 0.2 | Tombol standar / pill |
| `label` | Fredoka | 12 | 700 | 1.4 | 0.8 | Label section UPPERCASE (`SectionLabel`) |
| `badge` | Fredoka | 12 | 600 | 1.2 | 0.2 | Teks badge/chip |
| `caption` | Nunito | 12 | 700 | 1.35 | 0.1 | Subtitle, info jumlah pemain |

**Aturan:**
- Selalu `ClayText.xxx.copyWith(color: ...)` — jangan membuat `TextStyle` baru di widget.
- Warna teks hanya: `c.ink`, `c.secondaryText`, `ClayColors.navy`, atau `ClayColors.white`
  (putih hanya di atas warna gelap yang lolos kontras).
- Ukuran teks minimum **12**.
- Butuh gaya baru? Tambahkan ke `ClayText`, jangan inline.
- Font `PlusJakartaSans` & `JetBrainsMono` terdaftar di `pubspec.yaml` tapi belum dipakai —
  jangan dipakai tanpa menambah token ke `ClayText` terlebih dulu.

---

## 5. Spacing

Gunakan `ClaySpace`:

| Token | Nilai | Kegunaan umum |
| --- | --- | --- |
| `s4` | 4 | Padding vertikal badge |
| `s8` | 8 | Jarak ikon–teks, jarak antar sphere kecil |
| `s10` | 10 | Jarak label section → konten |
| `s12` | 12 | Padding horizontal kartu, jarak logo–judul, jarak elemen dalam hero |
| `s14` | 14 | Gap antar kartu grid, padding vertikal kartu |
| `s16` | 16 | Jarak kolom hero ↔ kotak kanan, padding horizontal tombol pill |
| `s20` | 20 | Padding layar, jarak antar section, padding hero |

### Ritme vertikal Home (acuan untuk layar lain)

```
Padding layar ............ 20 (semua sisi)
Header
  ↕ 20
Hero / Featured card
  ↕ 20
Section label/title
  ↕ 10
Konten section (grid/row, gap 14)
  ↕ 20
Section berikutnya ...
```

**Aturan:** jarak antar section = `s20`, judul → konten = `s10`, gap antar kartu = `s14`.

---

## 6. Radius

| Token | Nilai | Kegunaan |
| --- | --- | --- |
| `ClayRadius.sm` | 16 | Logo/ikon kotak kecil (48×48) |
| `ClayRadius.md` | 24 | Kartu game/challenge, kotak dalam, tombol persegi |
| `ClayRadius.lg` | 32 | Hero/featured card, kartu besar, ikon placeholder 112×112 |
| `ClayRadius.pill` | 999 | Tombol pill, badge, chip subtitle |

Aturan: elemen di dalam kartu harus memakai radius **≤** radius kartu induknya
(mis. kotak dalam `md` di dalam hero `lg`).

---

## 7. Elevasi & Bayangan (Clay Depth)

Efek clay dibuat oleh `ClaySurface` dari dua lapis:

1. **Bayangan luar** (drop shadow)
2. **Inner depth** (`ClayInnerShadowPainter`): gradien gelap di 24% bagian bawah + rim stroke 1.5–2.5dp di tepi bawah. **Tanpa highlight putih di atas.**

### Bayangan luar berwarna (saat `shadowColor` diisi) — **direkomendasikan untuk kartu berwarna**

Warna dasar = `Color.lerp(shadowColor, navy, 0.45)`

| State | Lapis | Offset | Blur | Alpha |
| --- | --- | --- | --- | --- |
| Raised | Key | (0, 6) | 10 | 0.30 |
| Raised | Ambient | (0, 12) | 20 | 0.16 |
| Pressed | Key | (0, 3) | 6 | 0.28 |

### Bayangan netral (`ClayElevation`)

| State | Offset | Blur | Alpha (dari `c.shadow`) |
| --- | --- | --- | --- |
| Raised | (0,6) + (0,12) | 10 + 20 | 0.28 + 0.16 |
| Pressed | (0,3) | 6 | 0.24 |
| Circle (sphere) | (0,4) | 8 | 0.24 |

**Aturan:**
- Kartu berwarna → `shadowColor` = warna `Deep` dari keluarga kartunya.
- Kotak putih di dalam kartu berwarna → `shadowColor` = warna `Deep` kartu induk (contoh: kotak pemain di hero memakai `lavenderDeep`).
- **Jangan** memakai `BoxShadow` manual atau `Card`/`elevation` Material. Selalu `ClaySurface`.

---

## 8. Ukuran & Layout

| Token `ClaySize` | Nilai | Kegunaan |
| --- | --- | --- |
| `minTouch` | 48 | Target sentuh minimum (otomatis di `ClayPressable`) |
| `maxContentWidth` | 480 | Lebar maksimum konten layar |
| `border` | 2 | Ketebalan border |
| `cardMinHeight` | 132 | Tinggi minimum kartu |
| `heroButtonHeight` | 44 | Tinggi tombol di hero |

### Ukuran elemen yang dipakai di Home

| Elemen | Ukuran |
| --- | --- |
| Logo app | 48×48, radius `sm`, ikon 24 |
| Sphere kartu game | Ø48, ikon 24 |
| Sphere kartu challenge | Ø44, ikon 22 |
| Sphere pemain (hero) | Ø28, gap 8 (grid 2×2) |
| Ikon play dalam tombol | lingkaran 20, ikon 14 |
| Sphere placeholder | Ø56 + halo ring (+12), ikon 28 |

### Shell layar standar

Semua layar utama memakai kerangka yang sama dengan Home:

```dart
Scaffold(
  backgroundColor: c.background,
  body: SafeArea(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ClaySize.maxContentWidth),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.all(ClaySpace.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [ /* section-section */ ],
          ),
        ),
      ),
    ),
  ),
);
```

### Grid kartu responsif

- 2 kolom, gap `s14`, lebar kartu = `(lebarTersedia - gap) / 2`.
- Tinggi kartu = `max(lebarKartu × rasio, tinggiDasar × textScale)` sehingga ikut membesar saat font diperbesar.

| Jenis | Rasio | Tinggi dasar |
| --- | --- | --- |
| Game card | 0.96 | 150 |
| Challenge card | 0.90 | 144 |

- Semua kartu dalam satu grid **harus berukuran identik** (sudah diuji di `test/home_screen_test.dart`).

---

## 9. Motion & Animasi

| Token `ClayDurations` | Nilai | Kegunaan |
| --- | --- | --- |
| `pressDown` | 120ms | Animasi tekan (curve `easeOutCubic`) |
| `pressUp` | 240ms | Animasi lepas (curve `easeOutBack` — memantul) |
| `entrance` | 460ms | Animasi masuk section |
| `stagger` | 60ms | Delay antar section (`index × 60ms`) |
| `route` | 240ms | Transisi halaman |

### Press feedback (`ClayPressable`)
- Skala 1.0 → 0.95, translasi Y 0 → 2.5dp, + `HapticFeedback.lightImpact()`.

### Entrance (`EntranceAnimation`)
- Fade (0–65% durasi, `easeOut`), slide Y 6% → 0, scale 0.97 → 1.0 (`easeOutBack`).
- Bungkus setiap section top-level dengan `EntranceAnimation(index: n)` berurutan dari 0.

### Transisi halaman (`AppRoutes.onGenerateRoute`)
- Masuk: slide Y 12% → 0 + scale 0.88 → 1.0 (`easeOutBack`), latar fade-in.

**Aturan wajib:** setiap animasi baru **harus** dimatikan bila
`MediaQuery.disableAnimationsOf(context)` bernilai `true` (reduce motion).

---

## 10. Komponen Dasar (Clay Widgets)

Lokasi: `lib/widgets/clay/`. **Gunakan komponen ini sebelum membuat yang baru.**

### `ClaySurface`
Permukaan clay dasar untuk semua kartu, tombol, badge, logo.

| Prop | Default | Catatan |
| --- | --- | --- |
| `color` | wajib | Warna solid (dipakai jika `gradient` null) |
| `gradient` | null | Gradien permukaan |
| `shadowColor` | null | Isi dengan warna `Deep` untuk bayangan berwarna |
| `radius` | `ClayRadius.md` | |
| `padding` | zero | |
| `pressed` | false | Bayangan versi ditekan |
| `isCircle` | false | Bentuk lingkaran |
| `width` / `height` | null | |

### `ClayPressable`
Pembungkus semua elemen interaktif: animasi tekan, haptic, min touch 48dp, semantik tombol.

```dart
ClayPressable(
  onTap: () => Navigator.of(context).pushNamed(AppRoutes.xxx),
  semanticLabel: AppStrings.xxxSemanticLabel,
  builder: (context, pressed) => ClaySurface(pressed: pressed, ...),
);
```
- **Jangan** memakai `GestureDetector`/`InkWell` langsung untuk elemen bergaya clay.
- Selalu isi `semanticLabel`.

### `ClaySphere`
Bola clay untuk ikon fitur & token pemain. Warna ikon otomatis `navy` di atas `primary`/`sky`/`white`, selain itu `white`. `hasHaloRing: true` untuk ikon hero/placeholder.

### `ClayBadge`
Chip pill kecil (mis. "Game unggulan"). Latar putih + teks `navy` di atas kartu berwarna. Mendukung `leading` widget dan `excludeSemantics`.

### `SectionLabel` & `SectionTitle` (`features/home/section_heading.dart`)
| Komponen | Gaya | Kapan |
| --- | --- | --- |
| `SectionLabel` | `label`, UPPERCASE, `ink` @ 75% | Section utama berupa daftar pilihan ("PILIH PERMAINAN") |
| `SectionTitle` | `title`, sentence case, `ink` | Section sekunder/tematik ("Tantangan") |

> Jika dipakai di luar Home, pindahkan ke `lib/widgets/clay/`.

### `EntranceAnimation`
Animasi masuk ber-stagger; lihat [§9](#9-motion--animasi).

---

## 11. Anatomi Home Screen

```
┌──────────────────────────────────────┐
│ [■] PLAYiT                           │  Header: logo royal 48×48 + headline + caption
│     Clay Party Edition               │
├──────────────────────────────────────┤
│ ┌──────────────────────────────────┐ │  Featured card (radius lg, heroGradient)
│ │ (Game unggulan)        ┌───────┐ │ │   - ClayBadge putih
│ │ Mainkan Ludo           │ ●  ●  │ │ │   - headline
│ │ (Main sekarang ▶)      │ ●  ●  │ │ │   - tombol pill coralDeep
│ └──────────────────────────────────┘ │   - kotak putih radius md + 4 sphere pemain
│                                      │
│ PILIH PERMAINAN                      │  SectionLabel
│ ┌──────────────┐  ┌──────────────┐   │
│ │     (●)      │  │     (●)      │   │  Grid 2×2 GameCard (radius md)
│ │    Ludo      │  │  Barricade   │   │
│ │ (2-4 pemain) │  │ (2-4 pemain) │   │
│ └──────────────┘  └──────────────┘   │
│ ┌──────────────┐  ┌──────────────┐   │
│ │  Hand Slap   │  │   Impostor   │   │
│ └──────────────┘  └──────────────┘   │
│                                      │
│ Tantangan                            │  SectionTitle
│ ┌──────────────┐  ┌──────────────┐   │  Row 2 ChallengeCard
│ │  Spin Wheel  │  │ Truth or Dare│   │
│ └──────────────┘  └──────────────┘   │
└──────────────────────────────────────┘
```

| Section | `EntranceAnimation.index` | File |
| --- | --- | --- |
| Header | 0 | `home_header.dart` |
| Featured card | 1 | `featured_game_card.dart` |
| Pilih permainan | 2 | `game_card.dart` (`GameGrid`) |
| Tantangan | 3 | `challenge_card.dart` (`ChallengeRow`) |

---

## 12. Pola Kartu

### 12.1 Game / Challenge Card (kartu fitur standar)

```
┌───────────────────────┐  ClaySurface
│         (●)           │   radius: md
│       Sphere          │   gradient: <keluarga surface>
│                       │   shadowColor: <warna Deep aksen>
│        Judul          │   padding: h12 / v14
│     ( subtitle )      │   Column spaceBetween, rata tengah
└───────────────────────┘
```

| Bagian | Spesifikasi |
| --- | --- |
| Sphere | Game Ø48/ikon 24 · Challenge Ø44/ikon 22 · ikon putih · warna aksen |
| Judul | `cardTitle` (game) / `cardTitleSm` (challenge), `c.ink`, 1 baris, ellipsis, rata tengah |
| Jarak judul → chip | 6 |
| Chip subtitle | Pill, latar `white` @ 65%, padding h10/v3, teks `caption` `c.ink`, 1 baris |
| Interaksi | Seluruh kartu dibungkus `ClayPressable` dengan `semanticLabel` |

Data kartu didefinisikan sebagai `const` list (`gameCardList`, `challengeCardList`) dengan data
class (`GameCardData`, `ChallengeCardData`). **Tambah game baru = tambah satu entry data**, bukan
membuat widget baru.

### 12.2 Featured / Hero Card

| Bagian | Spesifikasi |
| --- | --- |
| Container | `ClaySurface` radius `lg`, padding 20, `heroGradient`, `shadowColor: lavenderDeep` |
| Kiri (Expanded) | `ClayBadge` → 12 → `headline` → 12 → tombol pill |
| Jarak kiri ↔ kanan | 16 |
| Kanan | Kotak putih radius `md`, padding 12, berisi ilustrasi/sphere |
| Tombol pill | `coralDeep`, radius pill, padding h16/v10, teks `button` + lingkaran putih 20 berisi ikon play |
| Interaksi | Seluruh kartu satu target `ClayPressable`; tombol di dalamnya ikut state `pressed` induk |

---

## 13. Konten & Copywriting

- **Semua teks** di `AppStrings` (`lib/core/strings/app_strings.dart`). Dilarang string literal di widget.
- Bahasa: **Bahasa Indonesia**; nama game boleh tetap bahasa Inggris (Ludo, Hand Slap, Truth or Dare).
- Kapitalisasi: **sentence case** ("Main sekarang", "Game unggulan"). UPPERCASE hanya lewat `SectionLabel` (`toUpperCase()` di kode, string tetap sentence case).
- **Tanpa emoji** (diverifikasi oleh unit test lewat `AppStrings.all`). Setiap string baru wajib ditambahkan ke `AppStrings.all`.
- Subtitle jumlah pemain: format `"2-4 pemain"` / `"2 atau 4 pemain"`.
- Label semantik: tulis angka rentang dengan kata ("2 sampai 4 pemain"), simpan dengan suffix `...SemanticLabel`.
- Brand: selalu tulis **PLAYiT** (huruf `i` kecil).

---

## 14. Aksesibilitas

Standar minimum yang wajib dipenuhi setiap layar:

| Area | Aturan |
| --- | --- |
| Target sentuh | ≥ 48×48dp (otomatis via `ClayPressable.minTouchSize`) |
| Kontras teks | ≥ 4.5:1 teks normal, ≥ 3:1 teks besar (≥ 18.66dp bold / 24dp) |
| Kontras ikon bermakna | ≥ 3:1 terhadap latar |
| Text scaling | Jangan kunci `textScaler`; tinggi kontainer teks harus ikut `textScale` (lihat rumus grid) |
| Reduce motion | Hormati `MediaQuery.disableAnimationsOf` |
| Semantik | Elemen interaktif punya label; ikon dekoratif tidak dibacakan |
| Warna | Jangan menyampaikan informasi hanya dengan warna (mis. warna pemain + nama/nomor) |

### Referensi kontras palet

| Kombinasi | Rasio | Status |
| --- | --- | --- |
| `ink` di atas `background` / pastel `Light` | > 12:1 | ✅ |
| `secondaryText` di atas `background` | ≈ 8:1 | ✅ |
| `navy` di atas `primary` / `white` | > 9:1 | ✅ |
| `white` di atas `royal` | ≈ 9:1 | ✅ |
| `white` di atas `lavenderDeep` | ≈ 5:1 | ✅ |
| `white` di atas `coralDeep` (tombol "Main sekarang") | ≈ 3.0:1 | ⚠️ Gagal untuk teks 14dp |
| `white` di atas `amberDeep` | ≈ 2.6:1 | ⚠️ Hanya untuk ikon dekoratif |
| `white` di atas `mintDeep` | ≈ 2.9:1 | ⚠️ Hanya untuk ikon dekoratif |

> [!IMPORTANT]
> Untuk tombol berteks putih, gunakan warna dengan kontras ≥ 4.5:1 terhadap putih.
> Rekomendasi: tambahkan token `coralInk = Color(0xFFC2453F)` (≈ 5:1) untuk latar tombol,
> atau pakai teks `navy` di atas `primary`.

### Pengujian otomatis (disarankan untuk setiap layar baru)

```dart
final handle = tester.ensureSemantics();
await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
await expectLater(tester, meetsGuideline(textContrastGuideline));
handle.dispose();
```

Juga uji layout di lebar **320dp dengan text scale 1.3×** tanpa overflow (pola sudah ada di
`test/home_screen_test.dart`).

---

## 15. Do & Don't

| ✅ Do | ❌ Don't |
| --- | --- |
| `ClayText.title.copyWith(color: c.ink)` | `TextStyle(fontSize: 18, fontWeight: FontWeight.bold)` |
| `const SizedBox(height: ClaySpace.s20)` | `const SizedBox(height: 22)` |
| `BorderRadius.circular(ClayRadius.md)` | `BorderRadius.circular(20)` |
| `ClaySurface(shadowColor: ClayColors.mintDeep, ...)` | `Card(elevation: 4)` / `BoxShadow` manual |
| `ClayPressable(semanticLabel: ..., builder: ...)` | `GestureDetector(onTap: ...)` polos |
| `Icons.casino_rounded` | `Icons.casino` / `Icons.casino_outlined` |
| `Text(AppStrings.playNow)` | `Text('Main sekarang')` |
| Gradien 3 stop `topLeft → bottomRight` | Gradien dengan highlight putih / glare |
| Teks `c.ink` di atas pastel | Teks putih di atas pastel `Light`/`Mid` |
| Kartu dalam grid ukurannya identik | Tinggi kartu berbeda-beda dalam satu baris |
| Cek `disableAnimationsOf` di setiap animasi | Animasi yang tidak bisa dimatikan |

---

## 16. Checklist Sebelum Merge

- [ ] Tidak ada warna hex, ukuran font, spacing, radius, atau durasi yang di-hardcode di widget.
- [ ] Semua teks berasal dari `AppStrings` dan sudah ditambahkan ke `AppStrings.all`.
- [ ] Layar memakai shell standar (§8) dengan `maxContentWidth` 480 dan padding 20.
- [ ] Kartu/tombol memakai `ClaySurface` + `ClayPressable`.
- [ ] Warna fitur baru sudah didaftarkan di tabel pemetaan (§3.5) dan konsisten di semua layar.
- [ ] Section dibungkus `EntranceAnimation` dengan `index` berurutan.
- [ ] Kontras teks ≥ 4.5:1; target sentuh ≥ 48dp; label semantik ada.
- [ ] Tidak overflow di 320dp × text scale 1.3.
- [ ] Animasi mati saat reduce motion aktif.
- [ ] `flutter analyze` bersih dan `flutter test` lulus.

---

## 17. Catatan Inkonsistensi / Design Debt

Temuan dari kode Home saat ini yang sebaiknya dirapikan agar sistem desain makin konsisten:

| # | Temuan | Lokasi | Rekomendasi |
| --- | --- | --- | --- |
| 1 | Nama gradien tidak cocok dengan pemakai (Ludo memakai `handSlapGradient`, Barricade memakai `impostorGradient`, dst.) | `clay_colors.dart`, `game_card.dart`, `app_routes.dart` | Ganti nama berbasis warna: `peachGradient`, `coralGradient`, `mintGradient`, `skyGradient`, `lavenderGradient`, `butterGradient`. |
| 2 | Keluarga `violet*` sebenarnya berwarna kuning butter/gold | `clay_colors.dart` | Ganti nama menjadi `butterLight/Mid/Deep`. |
| 3 | `heroGradient` dan `spinWheelGradient` identik | `clay_colors.dart` | Satukan jadi `lavenderGradient`. |
| 4 | Angka magic di luar token: `6`, `10`, `3` (chip & tombol), `48`, `28`, `20`, `14` (ukuran ikon/sphere) | `game_card.dart`, `challenge_card.dart`, `featured_game_card.dart`, `home_header.dart` | Tambahkan token `ClaySpace.s6`, `ClaySpace.s2`/`s3`, dan `ClaySize.sphereMd/sphereSm/iconMd`. |
| 5 | Durasi transisi route hardcode 280/210ms, berbeda dari `ClayDurations.route` (240ms) | `app_routes.dart` | Pakai token; tambahkan `routeReverse` bila perlu. |
| 6 | `GameCard` & `ChallengeCard` hampir identik (duplikasi) | `features/home/` | Buat satu `ClayFeatureCard` dengan parameter ukuran sphere & gaya judul. |
| 7 | `ClayPressable` selalu memanggil `builder(context, false)`, jadi state `pressed` (bayangan pressed) tidak pernah tampil — hanya transform yang beranimasi | `clay_pressable.dart` | Tentukan perilaku resmi: hapus parameter `pressed` dari builder, atau teruskan state tekan yang sebenarnya. |
| 8 | Teks putih di tombol `coralDeep` kontras ≈ 3:1 | `featured_game_card.dart` | Pakai token gelap baru (`coralInk`) atau teks `navy`. |
| 9 | Label semantik mengandung kata "tombol" padahal `Semantics(button: true)` sudah mengumumkan peran; teks anak juga ikut dibacakan (dobel) | `app_strings.dart`, `clay_pressable.dart` | Hapus ", tombol" dari label dan tambahkan `excludeSemantics: true` pada `Semantics` di `ClayPressable`. |
| 10 | `ClayPressable` berbasis `GestureDetector` sehingga tidak bisa difokus/diaktifkan via keyboard atau switch access | `clay_pressable.dart` | Bungkus dengan `FocusableActionDetector` (ActivateIntent) + indikator fokus. |
| 11 | Hanya ada light mode | `clay_colors.dart`, `app_theme.dart` | Jika dark mode direncanakan, tambahkan `ClayColors.dark` dan cek ulang semua kontras. |
| 12 | `SectionLabel`/`SectionTitle` berada di folder fitur Home | `features/home/section_heading.dart` | Pindahkan ke `widgets/clay/` saat dipakai layar lain. |
| 13 | Font `PlusJakartaSans` & `JetBrainsMono` terdaftar tapi tidak dipakai | `pubspec.yaml` | Hapus atau definisikan perannya di `ClayText` (mis. angka skor → JetBrainsMono). |

