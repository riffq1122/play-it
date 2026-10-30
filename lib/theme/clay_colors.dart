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

  // Player colors (outside UI palette)
  static const red = Color(0xFFE5484D); // Player 3
  static const green = Color(0xFF2FA36B); // Player 4
  static const player1 = sky;
  static const player2 = primary;
  static const player3 = red;
  static const player4 = green;
  static const players = [player1, player2, player3, player4];

  // Light Mode Tokens (spec 1.1)
  static const light = ClayColors(
    background: Color(0xFFDCE8FA),
    surface: Color(0xFFF5F9FF),
    surfaceRaised: Color(0xFFFFFFFF),
    well: Color(0xFFCFE0F7),
    ink: Color(0xFF081140),
    secondaryText: Color(0xFF084594), // rule 1.3: royal on white card
    border: Color(0x42081140), // navy alpha 0.26 (0x42)
    shadow: Color(0x3D081140), // navy alpha 0.24 (0x3D)
    innerHighlight: Color(0x99FFFFFF), // white alpha 0.60 (0x99)
    innerShade: Color(0x33081140), // navy alpha 0.20 (0x33)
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
