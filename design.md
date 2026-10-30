# PLAYiT: Design Spec Layar Home (v2, lengkap)

| | |
|---|---|
| **Layar** | Home / Beranda |
| **Gaya** | Claymorphism, palet LapisLazuli |
| **Platform** | Flutter (Android & iOS, portrait) |
| **Mode** | Light dan Dark |
| **Referensi visual** | `playit_clay_v2.html`, tab "Beranda" |

Dokumen ini dibuat supaya bisa dipakai langsung oleh developer atau AI coding assistant tanpa perlu menebak nilai apa pun. Satuan: `dp` untuk dimensi, `sp` untuk teks.

---

## 0. Prinsip Desain

1. **Empuk, bukan keras.** Bentuk besar dan membulat, bayangan lembut, border tipis yang searah warna fill. Tidak ada outline hitam tebal.
2. **Satu aksi utama = satu warna.** Amber (`primary`) hanya untuk tombol aksi utama. Badge dan elemen dekoratif tidak boleh amber.
3. **Kontras dulu.** Teks di atas amber dan sky blue selalu navy. Teks di atas royal, indigo, dan merah selalu putih.
4. **Sentuh mudah.** Semua target sentuh minimal 48dp, teks minimal 12sp.
5. **Satu bahasa bentuk.** Radius hanya dari skala 16 / 24 / 32 / pill.

---

## 1. Design Tokens

### 1.1 Warna: palet

| Token | Light | Dark | Peran |
|---|---|---|---|
| `background` | `#DCE8FA` | `#050B29` | Latar layar |
| `surface` | `#F5F9FF` | `#0B1545` | Permukaan dasar |
| `surfaceRaised` | `#FFFFFF` | `#101A5A` | Kartu putih ("white clay") |
| `well` | `#CFE0F7` | `#070E33` | Area cekung, input |
| `ink` | `#081140` | `#F0F6FF` | Teks utama |
| `primary` | `#F9B949` | `#F9B949` | Aksi utama (amber) |
| `royal` | `#084594` | `#084594` | Kartu unggulan, Spin Wheel |
| `sky` | `#4B83DB` | `#4B83DB` | Selected, badge, ikon aksen |
| `indigo` | `#101A5A` | `#101A5A` | Kartu Truth or Dare |
| `border` | navy α 0.26 | sky α 0.32 | Border 2dp semua clay |
| `shadow` | navy α 0.24 | `#020514` α 0.75 | Bayangan luar |
| `innerHighlight` | putih α 0.60 | sky α 0.32 | Kilau dalam kiri-atas |
| `innerShade` | navy α 0.20 | `#020514` α 0.70 | Bayangan dalam kanan-bawah |

### 1.2 Warna pemain (di luar palet UI)

| Pemain | Fill | Teks/ikon di atasnya |
|---|---|---|
| 1 Biru | `#4B83DB` | `#081140` |
| 2 Kuning | `#F9B949` | `#081140` |
| 3 Merah | `#E5484D` | `#FFFFFF` (hanya ukuran ≥ 18sp bold) |
| 4 Hijau | `#2FA36B` | `#081140` |

### 1.3 Pasangan kontras (wajib dipatuhi)

| Latar | Teks/ikon | Rasio | Catatan |
|---|---|---|---|
| Amber `#F9B949` | Navy `#081140` | ≈ 10,6 : 1 | Lolos AA |
| Sky `#4B83DB` | Navy `#081140` | ≈ 4,8 : 1 | Lolos AA |
| Sky `#4B83DB` | Putih | ≈ 3,8 : 1 | **DILARANG** untuk teks kecil |
| Amber `#F9B949` | Putih | ≈ 1,7 : 1 | **DILARANG** |
| Royal `#084594` | Putih | ≈ 9,2 : 1 | Lolos AAA |
| Indigo `#101A5A` | Putih | > 12 : 1 | Lolos AAA |

**Teks sekunder 12sp di atas kartu putih:** light pakai `royal` (`#084594`), dark pakai `sky` (`#4B83DB`). Jangan pakai `sky` di atas putih (light) karena hanya 3,8:1.

### 1.4 Tipografi

Font: **Plus Jakarta Sans** (w600 / w700 / w800). **JetBrains Mono** (w700 / w800) hanya untuk angka dan counter (badge).

| Style | Ukuran | Berat | Line height | Letter spacing | Dipakai di |
|---|---|---|---|---|---|
| `headline` | 24sp | w800 | 1.2 | -0.02em | "PLAYiT", "Mainkan Ludo" |
| `title` | 18sp | w800 | 1.3 | 0 | "Tantangan" |
| `cardTitle` | 16sp | w800 | 1.3 | 0 | Judul kartu game |
| `cardTitleSm` | 14sp | w800 | 1.3 | 0 | Judul kartu tantangan, teks tombol |
| `button` | 14sp | w800 | 1.2 | 0 | Tombol sekunder |
| `buttonLg` | 16sp | w800 | 1.2 | 0 | Tombol primary penuh |
| `caption` | 12sp | w700 | 1.4 | 0 | Subtitle, info |
| `label` | 12sp | w800 | 1.4 | 0.06em | "PILIH PERMAINAN" (uppercase, opacity 0.75) |
| `badge` | 12sp | w800 (Mono) | 1.2 | 0 | Badge pill |

Uppercase **hanya** untuk `label`. Jangan uppercase untuk heading.

### 1.5 Spacing

Skala: `4 · 8 · 10 · 12 · 14 · 16 · 20`.

| Penggunaan | Nilai |
|---|---|
| Padding layar | 20 |
| Jarak antar section | 20 |
| Jarak label section ke isi | 10 |
| Gap grid kartu | 14 |
| Padding kartu game / tantangan | 16 |
| Padding hero | 20 |
| Gap dalam hero (kolom kiri) | 12 |
| Gap bola pemain di hero | 8 |

### 1.6 Radius

| Token | Nilai | Dipakai di |
|---|---|---|
| `radiusSm` | 16 | Kotak logo, tombol ikon |
| `radiusMd` | 24 | Kartu, tombol, kotak bola pemain |
| `radiusLg` | 32 | Hero card, container layar |
| `radiusPill` | 999 | Badge, bola (lingkaran) |

### 1.7 Resep clay (elevation)

Setiap permukaan clay terdiri dari **border 2dp + 1 bayangan luar + 2 bayangan dalam**.

| Level | Outer shadow | Inner highlight | Inner shade | Dipakai di |
|---|---|---|---|---|
| `raised` (default) | `0 8 16 -4` `shadow` | `0 4 6` `innerHighlight` | `0 -5 8` `innerShade` | Kartu, tombol, badge, bola |
| `pressed` | `0 2 6 -2` `shadow` | `0 -2 4` `innerHighlight` | `0 3 6` `innerShade` | Saat ditekan |
| `well` | tanpa | `0 -3 6` `innerHighlight` | `0 4 8` `shadow` (inset) | Area cekung (tidak dipakai di Home) |

Format: `offsetX offsetY blur spread`, spread ditulis di akhir bila ada.

> Flutter tidak punya inner shadow bawaan. Pakai `flutter_inset_shadow` (`BoxShadow(inset: true)`), atau tiru dengan gradient overlay tipis + dua outer shadow (terang kiri-atas, gelap kanan-bawah). Cek README paket untuk versi terbaru.

---

## 2. Layout

Layar scrollable vertikal. Konten dibatasi **lebar maksimum 480dp**, rata tengah (untuk tablet atau layar lebar).

```
SafeArea
└─ SingleChildScrollView (padding 20)
   └─ Column (gap 20)
      ├─ HomeHeader
      ├─ FeaturedGameCard
      ├─ Section "Pilih permainan"  → GameGrid (2 kolom)
      └─ Section "Tantangan"        → ChallengeRow (2 kolom)
```

Wireframe (lebar 360dp):

```
 20  ┌──────────────────────────────────────┐
     │ [▣48] PLAYiT              [● Party on]│  ← header, tinggi 48
     │       Clay Party Edition              │
 20  │                                       │
     │ ┌───────────────────────────────────┐ │
     │ │ [Game unggulan]         ┌───┬───┐ │ │  ← hero, radius 32
     │ │ Mainkan Ludo            │●30│●30│ │ │
     │ │ [Main sekarang →]  44   ├───┼───┤ │ │
     │ │                         │●30│●30│ │ │
     │ └─────────────────────────┴───┴───┘─┘ │
 20  │                                       │
     │ PILIH PERMAINAN                       │  ← label 12sp
     │ ┌────────────┐ 14 ┌────────────┐      │
     │ │ ●44        │    │ ●44        │      │  ← kartu, min tinggi 132
     │ │ Ludo       │    │ Barricade  │      │
     │ │ 2-4 pemain │    │ 2-4 pemain │      │
     │ └────────────┘    └────────────┘      │
     │ ┌────────────┐ 14 ┌────────────┐      │
     │ │ Hand Slap  │    │ Impostor   │      │
     │ └────────────┘    └────────────┘      │
 20  │                                       │
     │ Tantangan                             │  ← title 18sp
     │ ┌────────────┐ 14 ┌────────────┐      │
     │ │ ●40        │    │ ●40        │      │
     │ │ Spin Wheel │    │ Truth or   │      │
     │ │ Putar roda │    │ Dare       │      │
     │ └────────────┘    └────────────┘      │
 20  └──────────────────────────────────────┘
```

Lebar tiap kartu grid = `(lebarKonten - 14) / 2`. Di 360dp: `(320 - 14) / 2 = 153dp`.

### Perilaku responsif

| Kondisi | Perilaku |
|---|---|
| Lebar < 340dp | Tetap 2 kolom, judul kartu boleh 2 baris, tidak ada teks yang dipotong |
| Lebar > 480dp | Konten rata tengah, maks 480dp |
| Font scale hingga 1,3× | Tinggi kartu membesar mengikuti isi (`minHeight`, bukan tinggi tetap), tidak ada overflow |
| Orientasi | Portrait dikunci untuk MVP |

---

## 3. Komponen

### 3.1 HomeHeader

| Properti | Nilai |
|---|---|
| Tata letak | `Row`, `spaceBetween`, rata tengah vertikal |
| Kotak logo | 48×48, radius 16, clay `royal`, ikon gamepad putih 24dp |
| Gap logo ke teks | 12 |
| Judul | "PLAYiT", style `headline`, warna `ink` |
| Subtitle | "Clay Party Edition", style `caption`, warna: light `royal`, dark `sky` |
| Badge status | "● Party on", style `badge`, clay `sky`, teks navy, padding `4 × 12`, radius pill |

Badge status **non-interaktif**: tidak ada efek tekan, tidak masuk urutan fokus, `ExcludeSemantics` atau diberi label statis.

### 3.2 FeaturedGameCard (hero "Mainkan Ludo")

| Properti | Nilai |
|---|---|
| Surface | clay `royal`, radius 32, padding 20, level `raised` |
| Tata letak | `Row`, `spaceBetween`, rata tengah vertikal |
| Kolom kiri | `Column`, gap 12, rata kiri |
| Badge | "Game unggulan", clay `surfaceRaised`, teks navy (light) / putih (dark), style `badge` |
| Judul | "Mainkan Ludo", `headline`, putih |
| Tombol | "Main sekarang →", varian **primary-compact** (lihat 3.6) |
| Kotak kanan | clay `surfaceRaised`, radius 24, padding 10, grid 2×2, gap 8 |
| Bola pemain | 4 bola clay diameter 30, berisi warna pemain 1 sampai 4 (urutan: biru, kuning / merah, hijau) |
| Tindakan | Tombol dan area hero → `Navigator.pushNamed('/ludo')` |

Badge di hero **tidak boleh amber**. Di hero, amber hanya milik tombol.

### 3.3 SectionLabel

"PILIH PERMAINAN", style `label`, warna `ink` opacity 0.75, jarak ke grid 10.

### 3.4 GameCard (×4)

| Properti | Nilai |
|---|---|
| Surface | clay `surfaceRaised`, radius 24, padding 16, level `raised` |
| Ukuran | Lebar mengisi kolom, **tinggi minimum 132** |
| Tata letak | `Column`, `spaceBetween`, rata kiri |
| Bola ikon | Diameter 44, clay, ikon 22dp |
| Judul | `cardTitle`, warna `ink` |
| Subtitle | `caption`, warna sekunder (lihat 1.3) |
| Area tekan | Seluruh kartu |

| Game | Warna bola | Warna ikon | Subtitle | Route |
|---|---|---|---|---|
| Ludo | `#E5484D` | putih | 2-4 pemain | `/ludo` |
| Barricade | `primary` amber | **navy** | 2-4 pemain | `/barricade` |
| Hand Slap | `sky` | **navy** | 2 atau 4 pemain | `/handslap` |
| Impostor | `royal` | putih | 3-12 pemain | `/impostor` |

Tidak ada badge "2-4P" di pojok kartu (info dobel dengan subtitle).

### 3.5 ChallengeCard (×2)

| Properti | Nilai |
|---|---|
| Judul section | "Tantangan", style `title` |
| Surface | radius 24, padding 16, level `raised` |
| Tata letak | `Column`, gap 12, rata kiri |
| Bola ikon | Diameter 40, clay putih, ikon navy 20dp |
| Judul | `cardTitleSm`, putih |
| Subtitle | `caption`, putih opacity 0.85 |

| Kartu | Surface | Subtitle | Route |
|---|---|---|---|
| Spin Wheel | clay `royal` | Putar roda | `/spinwheel` |
| Truth or Dare | clay `indigo` | Tarik kartu | `/tod` |

### 3.6 Varian tombol yang muncul di Home

| Varian | Tinggi | Padding H | Radius | Fill | Teks | Dipakai |
|---|---|---|---|---|---|---|
| `primary-compact` | 44 | 16 | 24 | `primary` | Navy, `button` | "Main sekarang" |
| Kartu-tombol | ≥ 132 / auto | 16 | 24 | sesuai kartu | sesuai kartu | GameCard, ChallengeCard |

Area sentuh tombol 44dp **diperluas ke 48dp** lewat `InkWell`/`GestureDetector` dengan padding hit-test (visual tetap 44).

---

## 4. Ikon

Rekomendasi: Material Symbols **Rounded** supaya serasi dengan bentuk clay. Prototype memakai emoji sebagai placeholder.

| Elemen | Ikon Flutter | Prototype |
|---|---|---|
| Logo | `Icons.sports_esports_rounded` | 🎮 |
| Ludo | `Icons.casino_rounded` | 🎲 |
| Barricade | `Icons.shield_rounded` | 🛡️ |
| Hand Slap | `Icons.back_hand_rounded` | ✋ |
| Impostor | `Icons.person_search_rounded` | 🕵️ |
| Spin Wheel | `Icons.donut_large_rounded` | 🎡 |
| Truth or Dare | `Icons.style_rounded` | 🃏 |
| Panah "Main sekarang" | `Icons.arrow_forward_rounded` | → |

Ukuran ikon: 22dp di bola 44, 20dp di bola 40, 24dp di logo. Warna ikon mengikuti tabel kontras 1.3.

---

## 5. Teks (Copy)

| Elemen | Teks |
|---|---|
| Judul app | PLAYiT |
| Subtitle app | Clay Party Edition |
| Badge status | Party on |
| Badge hero | Game unggulan |
| Judul hero | Mainkan Ludo |
| Tombol hero | Main sekarang |
| Label section | Pilih permainan (ditampilkan uppercase oleh style) |
| Judul section | Tantangan |
| Subtitle game | 2-4 pemain · 2-4 pemain · 2 atau 4 pemain · 3-12 pemain |
| Kartu tantangan | Spin Wheel / Putar roda · Truth or Dare / Tarik kartu |

Semua string masuk `AppLocalizations` / file string terpusat, tidak ditulis langsung di widget.

---

## 6. Interaksi & Motion

### 6.1 Tekan (semua elemen interaktif)

| Fase | Perilaku | Durasi | Curve |
|---|---|---|---|
| Tekan | `scale 0.96`, geser turun 2dp, ganti ke bayangan `pressed` | 120ms | `Curves.easeOut` |
| Lepas | Kembali ke `scale 1.0`, posisi awal, bayangan `raised` | 240ms | `Curves.easeOutBack` |
| Haptic | `HapticFeedback.lightImpact()` saat `onTapDown` | n/a | n/a |
| Hover | **Tidak ada** | n/a | n/a |

Tap batal (jari geser keluar) = kembali ke keadaan semula seperti "lepas".

### 6.2 Animasi masuk layar

Setiap section (header, hero, label+grid, tantangan) muncul bergantian:

| Properti | Nilai |
|---|---|
| Efek | Fade 0→1 + geser naik 16dp + scale 0.97→1 |
| Durasi per section | 460ms |
| Curve | `Curves.easeOutBack` (opacity pakai `easeOut`) |
| Jeda antar section (stagger) | 60ms |

### 6.3 Reduce motion

Jika `MediaQuery.of(context).disableAnimations == true`: matikan animasi masuk dan efek `scale`, sisakan perubahan bayangan saja (tanpa durasi).

### 6.4 Navigasi

Transisi antar layar: `FadeThrough` atau `PageRouteBuilder` fade+slide 240ms. Tombol back sistem dari layar game kembali ke Home.

---

## 7. State

| State | Tampilan |
|---|---|
| Default | Resep `raised` |
| Pressed | Resep `pressed`, `scale 0.96` |
| Focus (TalkBack / keyboard) | Ring 3dp warna `sky` di luar border, offset 2dp |
| Dark mode | Token kolom Dark, `surfaceRaised` jadi `#101A5A` |
| Font scale besar | Kartu tumbuh ke bawah, tanpa overflow |
| Disabled | Tidak dipakai di Home |
| Loading / kosong / error | Tidak ada (konten statis) |

---

## 8. Aksesibilitas

- Semua target sentuh ≥ **48×48dp**. Tombol visual 44dp diberi `hitTestBehavior` + padding sampai 48.
- Teks minimum 12sp, tanpa pemotongan pada font scale 1,3×.
- `Semantics` per kartu (`button: true`), label contoh:
  - Ludo → "Ludo, 2 sampai 4 pemain, tombol"
  - Spin Wheel → "Spin Wheel, putar roda, tombol"
  - Hero → "Mainkan Ludo, game unggulan, tombol"
- Badge "Party on" diberi label "Status: Party on" atau dikecualikan dari semantics.
- Urutan fokus mengikuti urutan visual: header → hero → grid (kiri ke kanan, atas ke bawah) → tantangan.
- Warna bukan satu-satunya pembeda: ikon dan teks selalu menyertai warna.
- Kontras divalidasi di light **dan** dark mode (lihat 1.3).

---

## 9. Implementasi Flutter

### 9.1 Dependencies

```yaml
dependencies:
  google_fonts: ^latest
  flutter_inset_shadow: ^latest   # inner shadow; cek README versi terbaru
```

### 9.2 Struktur file

```
lib/
├─ theme/
│  ├─ clay_colors.dart       # ThemeExtension light & dark
│  ├─ clay_text.dart         # TextStyle sesuai tabel 1.4
│  └─ clay_tokens.dart       # radius, spacing, durasi
├─ widgets/clay/
│  ├─ clay_surface.dart
│  ├─ clay_pressable.dart    # efek tekan + haptic
│  ├─ clay_sphere.dart
│  └─ clay_badge.dart
└─ features/home/
   ├─ home_screen.dart
   ├─ home_header.dart
   ├─ featured_game_card.dart
   ├─ game_card.dart
   └─ challenge_card.dart
```

### 9.3 Token warna (ringkas)

```dart
@immutable
class ClayColors extends ThemeExtension<ClayColors> {
  const ClayColors({
    required this.background, required this.surface, required this.surfaceRaised,
    required this.ink, required this.border, required this.shadow,
    required this.innerHighlight, required this.innerShade,
  });
  final Color background, surface, surfaceRaised, ink,
      border, shadow, innerHighlight, innerShade;

  // Warna tetap di kedua mode
  static const primary = Color(0xFFF9B949);
  static const royal   = Color(0xFF084594);
  static const sky     = Color(0xFF4B83DB);
  static const indigo  = Color(0xFF101A5A);
  static const navy    = Color(0xFF081140);
  static const players = [Color(0xFF4B83DB), Color(0xFFF9B949),
                          Color(0xFFE5484D), Color(0xFF2FA36B)];

  static const light = ClayColors(
    background: Color(0xFFDCE8FA), surface: Color(0xFFF5F9FF),
    surfaceRaised: Color(0xFFFFFFFF), ink: Color(0xFF081140),
    border: Color(0x42081140), shadow: Color(0x3D081140),
    innerHighlight: Color(0x99FFFFFF), innerShade: Color(0x33081140),
  );
  static const dark = ClayColors(
    background: Color(0xFF050B29), surface: Color(0xFF0B1545),
    surfaceRaised: Color(0xFF101A5A), ink: Color(0xFFF0F6FF),
    border: Color(0x524B83DB), shadow: Color(0xBF020514),
    innerHighlight: Color(0x524B83DB), innerShade: Color(0xB3020514),
  );

  @override
  ClayColors copyWith() => this;
  @override
  ClayColors lerp(ThemeExtension<ClayColors>? other, double t) => this;
}
```

### 9.4 ClaySurface (resep clay)

```dart
import 'package:flutter/material.dart' hide BoxDecoration, BoxShadow;
import 'package:flutter_inset_shadow/flutter_inset_shadow.dart';

class ClaySurface extends StatelessWidget {
  const ClaySurface({super.key, required this.color, required this.child,
    this.radius = 24, this.padding = EdgeInsets.zero, this.pressed = false});
  final Color color; final Widget child; final double radius;
  final EdgeInsets padding; final bool pressed;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<ClayColors>()!;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: c.border, width: 2),
        boxShadow: pressed
          ? [BoxShadow(color: c.shadow, offset: const Offset(0, 2), blurRadius: 6, spreadRadius: -2),
             BoxShadow(color: c.innerShade, offset: const Offset(0, 3), blurRadius: 6, inset: true),
             BoxShadow(color: c.innerHighlight, offset: const Offset(0, -2), blurRadius: 4, inset: true)]
          : [BoxShadow(color: c.shadow, offset: const Offset(0, 8), blurRadius: 16, spreadRadius: -4),
             BoxShadow(color: c.innerHighlight, offset: const Offset(0, 4), blurRadius: 6, inset: true),
             BoxShadow(color: c.innerShade, offset: const Offset(0, -5), blurRadius: 8, inset: true)],
      ),
      child: child,
    );
  }
}
```

### 9.5 ClayPressable (efek tekan)

```dart
class ClayPressable extends StatefulWidget {
  const ClayPressable({super.key, required this.onTap, required this.builder});
  final VoidCallback onTap;
  final Widget Function(BuildContext, bool pressed) builder;
  @override State<ClayPressable> createState() => _ClayPressableState();
}

class _ClayPressableState extends State<ClayPressable> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) { HapticFeedback.lightImpact(); setState(() => _down = true); },
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down && !reduce ? 0.96 : 1.0,
        duration: Duration(milliseconds: reduce ? 0 : (_down ? 120 : 240)),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: AnimatedSlide(
          offset: _down && !reduce ? const Offset(0, 0.02) : Offset.zero,
          duration: Duration(milliseconds: reduce ? 0 : (_down ? 120 : 240)),
          curve: _down ? Curves.easeOut : Curves.easeOutBack,
          child: widget.builder(context, _down),
        ),
      ),
    );
  }
}
```

### 9.6 Kerangka HomeScreen

```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<ClayColors>()!;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  HomeHeader(),                 SizedBox(height: 20),
                  FeaturedGameCard(),           SizedBox(height: 20),
                  SectionLabel('Pilih permainan'), SizedBox(height: 10),
                  GameGrid(),                   SizedBox(height: 20),
                  SectionTitle('Tantangan'),    SizedBox(height: 10),
                  ChallengeRow(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
```

Grid game: pakai `Wrap` atau `GridView.count(shrinkWrap: true, physics: NeverScrollableScrollPhysics(), crossAxisCount: 2, mainAxisSpacing: 14, crossAxisSpacing: 14)` dengan tinggi kartu mengikuti isi (bukan `childAspectRatio` tetap) agar aman di font scale besar. Alternatif paling aman: dua `Row` berisi `Expanded` + `IntrinsicHeight`.

---

## 10. Checklist QA

- [ ] Light dan dark mode sama-sama terbaca, border dan bayangan tetap kelihatan.
- [ ] Tidak ada teks putih di atas amber atau sky blue.
- [ ] Semua target sentuh ≥ 48dp (uji dengan Accessibility Scanner / Layout Inspector).
- [ ] Tidak ada teks < 12sp.
- [ ] Font scale 1,3×: tidak ada overflow, kartu membesar wajar.
- [ ] Lebar 320dp dan 411dp: layout tetap rapi, tidak ada teks terpotong.
- [ ] Efek tekan: mengecil, memantul balik, haptic ringan terasa.
- [ ] Reduce motion aktif: tidak ada animasi scale/slide.
- [ ] Badge "Party on" tidak bisa ditekan dan tidak masuk urutan fokus.
- [ ] TalkBack membaca setiap kartu dengan label yang jelas dan urutan yang benar.
- [ ] Semua route (`/ludo`, `/barricade`, `/handslap`, `/impostor`, `/spinwheel`, `/tod`) terhubung (boleh placeholder).
- [ ] Tidak ada hex warna di dalam widget, semua lewat `ClayColors`.

---

## 11. Tidak Dibawa dari Prototype

- Panel navigasi kiri dan tab pindah layar di atas ponsel
- Badge "PDF HALAMAN" dan tombol tema di status bar
- Hover scale (tidak ada di mobile)
- Emoji sebagai ikon (diganti Material Symbols Rounded)
- Warna tetap `#084594` / `#4B83DB` pada subtitle di prototype: untuk Flutter ikuti aturan 1.3 (light `royal`, dark `sky`)
