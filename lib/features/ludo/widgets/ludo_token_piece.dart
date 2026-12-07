import 'package:flutter/material.dart';

import '../../../theme/clay_colors.dart';
import '../models/ludo_models.dart';
import 'ludo_color_theme.dart';

/// Komponen bidak Ludo bergaya **Koin Bintang** 3D dengan cincin tepi lebih gelap,
/// permukaan tengah lebih terang, dan bintang kecil di tengah tanpa angka/nama.
class LudoTokenPiece extends StatelessWidget {
  const LudoTokenPiece({
    super.key,
    required this.color,
    required this.size,
    this.isSelectable = false,
    this.isBlockade = false,
  });

  final LudoColor color;
  final double size;
  final bool isSelectable;
  final bool isBlockade;

  @override
  Widget build(BuildContext context) {
    final base = color.primaryColor;
    final outerRingTop = Color.lerp(base, ClayColors.navy, 0.12)!;
    final outerRingBottom = Color.lerp(base, ClayColors.navy, 0.34)!;
    final coinThicknessColor = Color.lerp(base, ClayColors.navy, 0.46)!;
    final innerLight = Color.lerp(base, ClayColors.white, 0.46)!;
    final innerMid = Color.lerp(base, ClayColors.white, 0.18)!;
    final innerRimColor = Color.lerp(base, ClayColors.navy, 0.25)!;
    final borderColor = isSelectable
        ? ClayColors.navy
        : (isBlockade ? ClayColors.navy : ClayColors.white);
    final borderWidth = isSelectable ? 2.2 : 1.4;
    final ringPadding = (size * 0.14).clamp(2.0, 6.0);

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ringPadding),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [outerRingTop, outerRingBottom],
        ),
        border: Border.all(
          color: borderColor,
          width: borderWidth,
        ),
        boxShadow: [
          // Ketebalan koin 3D di tepi bawah
          BoxShadow(
            color: coinThicknessColor,
            offset: Offset(0, (size * 0.07).clamp(1.2, 3.0)),
            blurRadius: 0,
          ),
          // Bayangan lembut di atas papan
          BoxShadow(
            color: ClayColors.navy.withValues(alpha: isSelectable ? 0.46 : 0.28),
            offset: Offset(0, (size * 0.12).clamp(2.0, 5.0)),
            blurRadius: isSelectable ? 6 : 3,
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [innerLight, innerMid, base],
            stops: const [0.0, 0.55, 1.0],
          ),
          border: Border.all(
            color: innerRimColor,
            width: 1.0,
          ),
        ),
        child: Center(
          child: Icon(
            Icons.star_rounded,
            size: size * 0.44,
            color: color.onPrimaryTextColor,
          ),
        ),
      ),
    );
  }
}
