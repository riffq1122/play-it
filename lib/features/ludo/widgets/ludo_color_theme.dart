import 'package:flutter/material.dart';

import '../../../theme/clay_colors.dart';
import '../models/ludo_models.dart';

/// Pemetaan warna Ludo ke token visual `ClayColors` sesuai `design.md`.
extension LudoColorTheme on LudoColor {
  /// Warna solid utama untuk token bidak & sphere pemain.
  Color get primaryColor {
    switch (this) {
      case LudoColor.red:
        return ClayColors.red;
      case LudoColor.green:
        return ClayColors.green;
      case LudoColor.yellow:
        return ClayColors.primary;
      case LudoColor.blue:
        return ClayColors.sky;
    }
  }

  /// Warna permukaan pastel terang (`*Light`).
  Color get surfaceLight {
    switch (this) {
      case LudoColor.red:
        return ClayColors.coralLight;
      case LudoColor.green:
        return ClayColors.mintLight;
      case LudoColor.yellow:
        return ClayColors.violetLight;
      case LudoColor.blue:
        return ClayColors.skyLight;
    }
  }

  /// Warna aksen pekat (`*Deep`) untuk bayangan berwarna (`shadowColor`).
  Color get deepAccent {
    switch (this) {
      case LudoColor.red:
        return ClayColors.coralDeep;
      case LudoColor.green:
        return ClayColors.mintDeep;
      case LudoColor.yellow:
        return ClayColors.violetDeep;
      case LudoColor.blue:
        return ClayColors.skyDeep;
    }
  }

  /// Gradien permukaan kartu 3-stop sesuai `design.md` §3.4.
  LinearGradient get gradient {
    switch (this) {
      case LudoColor.red:
        return ClayColors.impostorGradient;
      case LudoColor.green:
        return ClayColors.barricadeGradient;
      case LudoColor.yellow:
        return ClayColors.todGradient;
      case LudoColor.blue:
        return ClayColors.ludoGradient;
    }
  }

  /// Warna teks/ikon di atas `primaryColor` yang memenuhi kontras `design.md` §14.
  Color get onPrimaryTextColor {
    switch (this) {
      case LudoColor.red:
      case LudoColor.green:
        return ClayColors.white;
      case LudoColor.yellow:
      case LudoColor.blue:
        return ClayColors.navy;
    }
  }
}

