import 'package:flutter/material.dart';

@immutable
class ClayColors extends ThemeExtension<ClayColors> {
  const ClayColors({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.well,
    required this.ink,
    required this.secondaryText,
    required this.border,
    required this.shadow,
    required this.innerHighlight,
    required this.innerShade,
  });

  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color well;
  final Color ink;
  final Color secondaryText;
  final Color border;
  final Color shadow;
  final Color innerHighlight;
  final Color innerShade;

  // Static constant colors (UI palette)
  static const primary = Color(0xFFF9B949); // Golden Amber
  static const royal = Color(0xFF084594); // Royal Lapis Blue
  static const sky = Color(0xFF4B83DB); // Sky Azure Blue
  static const indigo = Color(0xFF101A5A); // Deep Indigo
  static const navy = Color(0xFF081140); // Midnight Navy
  static const white = Color(0xFFFFFFFF);

  // TOD (Truth or Dare) Palette
  static const truthDark = Color(0xFF233F81);
  static const truthLight = Color(0xFF6390F9);
  static const dareDark = Color(0xFF622381);
  static const dareLight = Color(0xFFD463F9);

  // Matte Pastel Clay Palette (matching the new soft matte clay reference)
  static const coralLight = Color(0xFFFFC2C7); // Soft Pastel Pink/Coral surface
  static const coralMid = Color(0xFFFFB3BA);
  static const coralDeep = Color(0xFFE86F68); // Coral accent / button / icon

  static const amberLight = Color(0xFFFFDFC2); // Soft Pastel Peach surface
  static const amberMid = Color(0xFFFCD2AF);
  static const amberDeep = Color(0xFFE58A4E); // Peach/Terra accent

  static const skyLight = Color(0xFFBDE0FE); // Soft Pastel Sky Blue surface
  static const skyMid = Color(0xFFAAD6FC);
  static const skyDeep = Color(0xFF4A8FE7); // Sky Blue accent

  static const mintLight = Color(0xFFB2DFDB); // Soft Pastel Mint surface
  static const mintMid = Color(0xFF9EDBD0);
  static const mintDeep = Color(0xFF38A88E); // Mint Green accent

  static const lavenderLight = Color(0xFFD0C4FC); // Soft Pastel Lavender surface
  static const lavenderMid = Color(0xFFC3B5FA);
  static const lavenderDeep = Color(0xFF6B5AE0); // Lavender Purple accent

  static const violetLight = Color(0xFFFFF0B8); // Soft Pastel Butter Yellow
  static const violetMid = Color(0xFFFCE69C);
  static const violetDeep = Color(0xFFD99B26); // Warm Gold accent

  // Subtle Matte Clay Gradients (no harsh white lighting, just natural matte clay tone)
  static const ludoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFC4E4FF), skyLight, skyMid],
    stops: [0.0, 0.5, 1.0],
  );

  static const barricadeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFB9EBE0), mintLight, mintMid],
    stops: [0.0, 0.5, 1.0],
  );

  static const handSlapGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFE5CE), amberLight, amberMid],
    stops: [0.0, 0.5, 1.0],
  );

  static const impostorGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFCDD2), coralLight, coralMid],
    stops: [0.0, 0.5, 1.0],
  );

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD8CEFF), lavenderLight, lavenderMid],
    stops: [0.0, 0.5, 1.0],
  );

  static const spinWheelGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD8CEFF), lavenderLight, lavenderMid],
    stops: [0.0, 0.5, 1.0],
  );

  static const todGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFF4C7), violetLight, violetMid],
    stops: [0.0, 0.5, 1.0],
  );

  // Player colors (outside UI palette)
  static const red = Color(0xFFE5484D); // Player 3
  static const green = Color(0xFF2FA36B); // Player 4
  static const player1 = sky;
  static const player2 = primary;
  static const player3 = red;
  static const player4 = green;
  static const players = [player1, player2, player3, player4];

  // Light Mode Tokens (Matte Clay with crisp defined drop shadows & zero top glare)
  static const light = ClayColors(
    background: Color(0xFFF7F9FC),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    well: Color(0xFFE9EFF8),
    ink: Color(0xFF141B41),
    secondaryText: Color(0xFF3E4C7A),
    border: Color(0x18081140),
    shadow: Color(0x3D141B41), // firmer, well-defined drop shadow
    innerHighlight: Color(0x00FFFFFF), // lighting removed as requested
    innerShade: Color(0x29081140), // firmer bottom 3D clay thickness rim
  );

  @override
  ClayColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? well,
    Color? ink,
    Color? secondaryText,
    Color? border,
    Color? shadow,
    Color? innerHighlight,
    Color? innerShade,
  }) {
    return ClayColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      well: well ?? this.well,
      ink: ink ?? this.ink,
      secondaryText: secondaryText ?? this.secondaryText,
      border: border ?? this.border,
      shadow: shadow ?? this.shadow,
      innerHighlight: innerHighlight ?? this.innerHighlight,
      innerShade: innerShade ?? this.innerShade,
    );
  }

  @override
  ClayColors lerp(ThemeExtension<ClayColors>? other, double t) {
    if (other is! ClayColors) return this;
    return ClayColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceRaised: Color.lerp(surfaceRaised, other.surfaceRaised, t)!,
      well: Color.lerp(well, other.well, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      border: Color.lerp(border, other.border, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      innerHighlight: Color.lerp(innerHighlight, other.innerHighlight, t)!,
      innerShade: Color.lerp(innerShade, other.innerShade, t)!,
    );
  }
}

extension ClayContext on BuildContext {
  ClayColors get clay {
    final themeExtension = Theme.of(this).extension<ClayColors>();
    return themeExtension ?? ClayColors.light;
  }
}
