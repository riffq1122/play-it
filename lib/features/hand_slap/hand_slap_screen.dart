import 'package:flutter/material.dart';

import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_pressable.dart';
import '../../widgets/clay/clay_surface.dart';
import 'hand_slap_game_screen.dart';

export 'hand_slap_game_screen.dart';

/// Halaman Setup SEMENTARA untuk Hand Slap.
/// Berisi satu tombol "Mulai" di tengah yang membuka [HandSlapGameScreen].
class HandSlapScreen extends StatelessWidget {
  const HandSlapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ClayColors.navy,
      body: Center(
        child: ClayPressable(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const HandSlapGameScreen(),
              ),
            );
          },
          semanticLabel: 'Mulai',
          builder: (context, pressed) {
            return ClaySurface(
              color: ClayColors.primary,
              shadowColor: ClayColors.amberDeep,
              radius: ClayRadius.md,
              pressed: pressed,
              padding: const EdgeInsets.symmetric(
                horizontal: 32,
                vertical: ClaySpace.s16,
              ),
              child: Text(
                'Mulai',
                style: ClayText.headline.copyWith(
                  color: ClayColors.navy,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
