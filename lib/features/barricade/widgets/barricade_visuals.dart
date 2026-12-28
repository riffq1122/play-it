import 'package:flutter/material.dart';

import '../../../core/services/app_audio_service.dart';
import '../../../core/strings/barricade_strings.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../models/barricade_models.dart';

/// Pion pemain berbentuk lingkaran Clay 3D yang seragam untuk keempat warna pemain
/// (Biru, Oranye, Hijau, Merah): gradien lembut + highlight mengilap + bayangan halus,
/// tanpa border hitam tebal. Pion yang sedang mendapat giliran ditandai dengan
/// glow/cincin lembut sesuai warna pemainnya.
class BarricadePawnWidget extends StatelessWidget {
  const BarricadePawnWidget({
    super.key,
    required this.playerIndex,
    this.size = 26,
    this.isActiveTurn = false,
  });

  final int playerIndex;
  final double size;
  final bool isActiveTurn;

  @override
  Widget build(BuildContext context) {
    final baseColor = BarricadePlayer.colorOf(playerIndex);
    final lighterTint = Color.lerp(baseColor, ClayColors.white, 0.42)!;
    final darkerShade = Color.lerp(baseColor, ClayColors.navy, 0.24)!;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: const Alignment(-0.32, -0.38),
          radius: 0.95,
          colors: [
            lighterTint,
            baseColor,
            darkerShade,
          ],
          stops: const [0.0, 0.60, 1.0],
        ),
        border: Border.all(
          color: isActiveTurn
              ? ClayColors.white.withValues(alpha: 0.95)
              : ClayColors.white.withValues(alpha: 0.45),
          width: isActiveTurn ? 2.2 : 1.2,
        ),
        boxShadow: [
          if (isActiveTurn)
            BoxShadow(
              color: baseColor.withValues(alpha: 0.65),
              blurRadius: 8,
              spreadRadius: 2.0,
            ),
          BoxShadow(
            color: darkerShade.withValues(alpha: 0.32),
            offset: const Offset(0, 2.5),
            blurRadius: 4,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Sorotan cahaya kecil (glossy highlight) seragam di bagian kiri-atas pion
          Positioned(
            left: size * 0.20,
            top: size * 0.14,
            child: Container(
              width: size * 0.34,
              height: size * 0.18,
              decoration: BoxDecoration(
                color: ClayColors.white.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(ClayRadius.pill),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Batang kapsul barikade berwarna dengan 3 titik kecil di tengahnya,
/// menggunakan warna pemain atau warna status valid/error dari palet `design.md`.
class BarricadeCapsuleBar extends StatelessWidget {
  const BarricadeCapsuleBar({
    super.key,
    required this.color,
    required this.orientation,
    this.width = 56,
    this.height = 12,
    this.isPreview = false,
  });

  final Color color;
  final BarricadeOrientation orientation;
  final double width;
  final double height;
  final bool isPreview;

  @override
  Widget build(BuildContext context) {
    final isHorizontal = orientation == BarricadeOrientation.horizontal;
    final darkerBorder = Color.lerp(color, ClayColors.navy, 0.28)!;
    final dotColor = color == ClayColors.primary
        ? ClayColors.navy
        : ClayColors.white.withValues(alpha: 0.92);
    final thickness = isHorizontal ? height : width;
    final dotSize = (thickness * 0.36).clamp(2.5, 5.0);

    final dots = List<Widget>.generate(3, (index) {
      return Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isHorizontal ? 2.5 : 0.0,
          vertical: isHorizontal ? 0.0 : 2.5,
        ),
        child: Container(
          width: dotSize,
          height: dotSize,
          decoration: BoxDecoration(
            color: dotColor,
            shape: BoxShape.circle,
          ),
        ),
      );
    });

    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isPreview ? color.withValues(alpha: 0.92) : color,
        borderRadius: BorderRadius.circular(ClayRadius.pill),
        border: Border.all(
          color: isPreview
              ? ClayColors.white
              : ClayColors.white.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: darkerBorder.withValues(alpha: 0.28),
            offset: const Offset(0, 2),
            blurRadius: 3.5,
          ),
        ],
      ),
      child: isHorizontal
          ? Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: dots,
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: dots,
            ),
    );
  }
}

/// Panel tabletop di masing-masing sisi pemain (Atas, Bawah, Kiri, Kanan).
/// - Untuk sisi Atas & Bawah (`isSidePanel = false`): bentuk bar horizontal proporsional.
/// - Untuk sisi Kiri & Kanan (`isSidePanel = true`): lebih ramping dengan susunan ringkas
///   agar papan 9x9 di tengah mendapatkan ruang lebar maksimal.
class BarricadeSidePlayerPanel extends StatelessWidget {
  const BarricadeSidePlayerPanel({
    super.key,
    required this.player,
    required this.isCurrentTurn,
    required this.isWallModeActive,
    required this.canConfirmWall,
    required this.validationError,
    required this.onToggleWallMode,
    required this.onRotateWall,
    required this.onConfirmWall,
    this.isSidePanel = false,
  });

  final BarricadePlayer player;
  final bool isCurrentTurn;
  final bool isWallModeActive;
  final bool canConfirmWall;
  final String? validationError;
  final VoidCallback onToggleWallMode;
  final VoidCallback onRotateWall;
  final VoidCallback onConfirmWall;
  final bool isSidePanel;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final playerColor = player.color;
    final hasWalls = player.wallsRemaining > 0;

    return RepaintBoundary(
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: isCurrentTurn ? 1.0 : 0.48,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 200),
          scale: isCurrentTurn ? 1.02 : 0.96,
          child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Kontrol mini saat pemain aktif mengetuk batang barikade untuk pasang garis
            if (isCurrentTurn && isWallModeActive) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: ClaySpace.s4),
                child: Wrap(
                  spacing: ClaySpace.s4,
                  runSpacing: ClaySpace.s4,
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ClayPressable(
                      onTap: onRotateWall,
                      minTouchSize: 28,
                      semanticLabel: BarricadeStrings.rotateWallSemantic,
                      builder: (context, pressed) => ClaySurface(
                        color: ClayColors.skyLight,
                        shadowColor: ClayColors.skyDeep,
                        radius: ClayRadius.pill,
                        pressed: pressed,
                        padding: const EdgeInsets.symmetric(
                          horizontal: ClaySpace.s8,
                          vertical: 3,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.rotate_right_rounded,
                              size: 13,
                              color: ClayColors.navy,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              BarricadeStrings.rotateWallButton,
                              style: ClayText.badge.copyWith(
                                color: ClayColors.navy,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (canConfirmWall)
                      ClayPressable(
                        onTap: onConfirmWall,
                        minTouchSize: 28,
                        tapSfx: null,
                        semanticLabel: BarricadeStrings.placeWallSemantic,
                        builder: (context, pressed) => ClaySurface(
                          color: ClayColors.mintDeep,
                          shadowColor: ClayColors.mintDeep,
                          radius: ClayRadius.pill,
                          pressed: pressed,
                          padding: const EdgeInsets.symmetric(
                            horizontal: ClaySpace.s8,
                            vertical: 3,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.check_rounded,
                                size: 13,
                                color: ClayColors.white,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                BarricadeStrings.placeWallButton,
                                style: ClayText.badge.copyWith(
                                  color: ClayColors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ClayPressable(
                      onTap: onToggleWallMode,
                      minTouchSize: 28,
                      semanticLabel: BarricadeStrings.cancelWallSemantic,
                      builder: (context, pressed) => ClaySurface(
                        color: ClayColors.coralLight,
                        shadowColor: ClayColors.coralDeep,
                        radius: ClayRadius.pill,
                        pressed: pressed,
                        padding: const EdgeInsets.symmetric(
                          horizontal: ClaySpace.s8,
                          vertical: 3,
                        ),
                        child: Text(
                          BarricadeStrings.cancelWallButton,
                          style: ClayText.badge.copyWith(
                            color: ClayColors.navy,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (validationError != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: ClaySpace.s4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ClaySpace.s8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: ClayColors.coralLight,
                      borderRadius: BorderRadius.circular(ClayRadius.pill),
                      border: Border.all(
                        color: ClayColors.coralDeep,
                        width: 1.2,
                      ),
                    ),
                    child: Text(
                      validationError!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ClayText.badge.copyWith(
                        color: ClayColors.navy,
                        fontSize: 9.5,
                      ),
                    ),
                  ),
                ),
            ],

            // Kartu Panel Sisi Pemain
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: (isCurrentTurn && hasWalls)
                  ? () {
                      AppAudioService.instance.playSfx(SfxType.tap);
                      onToggleWallMode();
                    }
                  : null,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    isSidePanel ? ClayRadius.sm : ClayRadius.md,
                  ),
                  border: Border.all(
                    color: isCurrentTurn
                        ? playerColor
                        : Colors.transparent,
                    width: isCurrentTurn ? 2.0 : 1.0,
                  ),
                  boxShadow: isCurrentTurn
                      ? [
                          BoxShadow(
                            color: playerColor.withValues(alpha: 0.28),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: ClaySurface(
                  color: isCurrentTurn
                      ? (isWallModeActive
                          ? ClayColors.violetLight
                          : ClayColors.mintLight)
                      : c.surface,
                  gradient: isCurrentTurn
                      ? (isWallModeActive
                          ? ClayColors.todGradient
                          : ClayColors.barricadeGradient)
                      : null,
                  shadowColor: isCurrentTurn ? playerColor : null,
                  radius: isSidePanel ? ClayRadius.sm : ClayRadius.md,
                  padding: EdgeInsets.symmetric(
                    horizontal: isSidePanel ? ClaySpace.s8 : ClaySpace.s12,
                    vertical: isSidePanel ? 4 : ClaySpace.s8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BarricadePawnWidget(
                        playerIndex: player.index,
                        size: isSidePanel ? 16 : 20,
                        isActiveTurn: isCurrentTurn,
                      ),
                      const SizedBox(width: ClaySpace.s6),
                      Flexible(
                        child: Text(
                          player.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ClayText.badge.copyWith(
                            color: c.ink,
                            fontSize: isSidePanel ? 10.5 : 12,
                          ),
                        ),
                      ),
                      SizedBox(width: isSidePanel ? ClaySpace.s6 : ClaySpace.s8),
                      Icon(
                        Icons.view_module_rounded,
                        size: isSidePanel ? 12 : 14,
                        color: c.ink,
                      ),
                      const SizedBox(width: 2),
                      if (!isSidePanel) ...[
                        Text(
                          BarricadeStrings.wallsLeftLabel,
                          style: ClayText.caption.copyWith(
                            color: c.ink,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: ClaySpace.s4),
                      ],
                      Text(
                        '${player.wallsRemaining}/${BarricadePlayer.maxWalls}',
                        style: ClayText.badge.copyWith(
                          color: c.ink,
                          fontSize: isSidePanel ? 10.5 : 12,
                        ),
                      ),
                      SizedBox(width: isSidePanel ? ClaySpace.s6 : ClaySpace.s8),
                      Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: isWallModeActive
                              ? ClayColors.navy.withValues(alpha: 0.14)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(ClayRadius.pill),
                        ),
                        child: BarricadeCapsuleBar(
                          color: hasWalls ? playerColor : c.secondaryText,
                          orientation: BarricadeOrientation.horizontal,
                          width: isSidePanel ? 32 : 44,
                          height: isSidePanel ? 8.5 : 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}


/// Tombol kembali (←) bergaya sama persis dengan tombol back di gameplay Impostor
/// (`ImpostorScaffold`): kotak membulat putih, bayangan `skyDeep`, ukuran 48x48,
/// ikon `Icons.arrow_back_rounded` warna `ink`.
class BarricadeBackButton extends StatelessWidget {
  const BarricadeBackButton({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClayPressable(
      onTap: onTap,
      semanticLabel: ImpostorStrings.backButtonSemanticLabel,
      builder: (context, pressed) => ClaySurface(
        color: ClayColors.white,
        shadowColor: ClayColors.skyDeep,
        radius: ClayRadius.sm,
        pressed: pressed,
        width: ClaySize.minTouch,
        height: ClaySize.minTouch,
        child: Center(
          child: ExcludeSemantics(
            child: Icon(
              Icons.arrow_back_rounded,
              size: 22,
              color: c.ink,
            ),
          ),
        ),
      ),
    );
  }
}

/// Dialog konfirmasi keluar yang meniru dialog keluar gameplay Impostor
/// (`ImpostorScaffold`). Mengembalikan `true` jika pemain memilih Keluar.
Future<bool> showBarricadeExitDialog(BuildContext context) async {
  final c = context.clay;
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: ClaySurface(
            color: c.surface,
            shadowColor: ClayColors.coralDeep,
            radius: ClayRadius.lg,
            padding: const EdgeInsets.all(ClaySpace.s20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  ImpostorStrings.exitDialogTitle,
                  style: ClayText.title.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClaySpace.s10),
                Text(
                  ImpostorStrings.exitDialogMessage,
                  style: ClayText.caption.copyWith(color: c.secondaryText),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClaySpace.s20),
                Row(
                  children: [
                    Expanded(
                      child: ClayPressable(
                        onTap: () => Navigator.of(dialogContext).pop(false),
                        semanticLabel: ImpostorStrings.cancel,
                        builder: (context, pressed) => ClaySurface(
                          color: c.well,
                          radius: ClayRadius.md,
                          pressed: pressed,
                          padding: const EdgeInsets.symmetric(
                            vertical: ClaySpace.s12,
                          ),
                          child: Center(
                            child: Text(
                              ImpostorStrings.cancel,
                              style: ClayText.button.copyWith(color: c.ink),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: ClaySpace.s12),
                    Expanded(
                      child: ClayPressable(
                        onTap: () => Navigator.of(dialogContext).pop(true),
                        semanticLabel: ImpostorStrings.exitGame,
                        builder: (context, pressed) => ClaySurface(
                          color: ClayColors.coralLight,
                          gradient: ClayColors.impostorGradient,
                          shadowColor: ClayColors.coralDeep,
                          radius: ClayRadius.md,
                          pressed: pressed,
                          padding: const EdgeInsets.symmetric(
                            vertical: ClaySpace.s12,
                          ),
                          child: Center(
                            child: Text(
                              ImpostorStrings.exitGame,
                              style: ClayText.button.copyWith(color: c.ink),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return result ?? false;
}
