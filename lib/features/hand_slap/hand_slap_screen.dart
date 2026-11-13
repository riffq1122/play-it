import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/strings/hand_slap_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_pressable.dart';
import '../../widgets/clay/clay_surface.dart';
import 'controllers/hand_slap_controller.dart';

class HandSlapScreen extends StatefulWidget {
  const HandSlapScreen({super.key});

  @override
  State<HandSlapScreen> createState() => _HandSlapScreenState();
}

class _HandSlapScreenState extends State<HandSlapScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HandSlapController>().resetGame();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF5D89CC),
      body: Consumer<HandSlapController>(
        builder: (context, controller, _) {
          return LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final h = constraints.maxHeight;
              final scaleX = w / 412.0;
              final scaleY = h / 917.0;
              final scale = math.min(scaleX, scaleY);

              return Container(
                width: w,
                height: h,
                clipBehavior: Clip.hardEdge,
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.center,
                    radius: 0.95,
                    colors: [
                      Color(0xFF88ADE7),
                      Color(0xE6AACBFF),
                      Color(0xBF7095CE),
                      Color(0xFF3F6DB5),
                    ],
                    stops: [0.008, 0.438, 0.774, 1.0],
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // 1. Background riak air & lingkaran putih tengah (Group 9)
                    Positioned(
                      left: (w - 416.24 * scale) / 2,
                      top: (h - 714.78 * scale) / 2 + (15 * scale),
                      width: 416.24 * scale,
                      height: 714.78 * scale,
                      child: IgnorePointer(
                        child: SvgPicture.asset(
                          'assets/svg/hs_water_bg.svg',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),

                    // 2. Ikan Oranye di tengah (Union)
                    Positioned(
                      left: (w - 150.5 * scale) / 2,
                      top: (h - 81.47 * scale) / 2,
                      width: 150.5 * scale,
                      height: 81.47 * scale,
                      child: IgnorePointer(
                        child: AnimatedScale(
                          scale: controller.grabbingPlayer != null ? 1.12 : 1.0,
                          duration: const Duration(milliseconds: 160),
                          curve: Curves.easeOutBack,
                          child: SvgPicture.asset(
                            'assets/svg/hs_fish.svg',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),

                    // 3. Efek Bintang saat ikan tertangkap (stars)
                    Positioned(
                      left: (w - 180 * scale) / 2,
                      top: (h - 180 * scale) / 2,
                      width: 180 * scale,
                      height: 180 * scale,
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          opacity: controller.grabbingPlayer != null ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 140),
                          child: AnimatedScale(
                            scale: controller.grabbingPlayer != null ? 1.05 : 0.6,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutBack,
                            child: SvgPicture.asset(
                              'assets/svg/hs_stars.svg',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 4. Cakar Kucing (AnimatedPositioned) sesuai mode 2 atau 4 pemain
                    ..._buildPaws(
                      controller: controller,
                      w: w,
                      h: h,
                      scale: scale,
                    ),

                    // 5. Jaring Laba-laba (Group 14) di atas ikan saat Fase Menunggu
                    Positioned(
                      left: (w - 250 * scale) / 2,
                      top: (h - 250 * scale) / 2,
                      width: 250 * scale,
                      height: 250 * scale,
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          opacity: controller.isWaiting ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 150),
                          curve: Curves.easeOut,
                          child: SvgPicture.asset(
                            'assets/svg/hs_spiderweb.svg',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),

                    // 6. Tombol Tap Pemain & Indikator Skor/Beku
                    ..._buildPlayerButtons(
                      controller: controller,
                      w: w,
                      h: h,
                      scale: scale,
                    ),

                    // 7. Kontrol HUD Samping (Back & Mode 2P/4P)
                    _buildSideControls(context, controller, h),

                    // 8. Overlay Pemenang saat mencapai targetScore
                    if (controller.isGameOver && controller.winnerIndex != null)
                      _buildWinnerOverlay(context, controller),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  List<Widget> _buildPaws({
    required HandSlapController controller,
    required double w,
    required double h,
    required double scale,
  }) {
    final pawW = 148.0 * scale;
    final pawH = 480.0 * scale;
    final centerX = (w - pawW) / 2;
    final centerY = (h - pawH) / 2;

    if (controller.playerMode == 2) {
      final isP0Grabbing = controller.grabbingPlayer == 0;
      final isP1Grabbing = controller.grabbingPlayer == 1;

      return [
        // Pemain 1 (Atas Tengah) - menghadap ke bawah (180 derajat)
        AnimatedPositioned(
          key: const ValueKey('paw_2p_top'),
          duration: Duration(milliseconds: isP0Grabbing ? 130 : 260),
          curve: isP0Grabbing ? Curves.easeOutBack : Curves.easeInOutCubic,
          left: centerX,
          top: isP0Grabbing ? centerY - (195 * scale) : -pawH * 0.62,
          width: pawW,
          height: pawH,
          child: IgnorePointer(
            child: Transform.rotate(
              angle: math.pi,
              child: SvgPicture.asset(
                'assets/svg/hs_paw_tl.svg',
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),

        // Pemain 2 (Bawah Tengah) - menghadap ke atas (0 derajat)
        AnimatedPositioned(
          key: const ValueKey('paw_2p_bottom'),
          duration: Duration(milliseconds: isP1Grabbing ? 130 : 260),
          curve: isP1Grabbing ? Curves.easeOutBack : Curves.easeInOutCubic,
          left: centerX,
          top: isP1Grabbing ? centerY + (195 * scale) : h - pawH * 0.38,
          width: pawW,
          height: pawH,
          child: IgnorePointer(
            child: SvgPicture.asset(
              'assets/svg/hs_paw_br.svg',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ];
    }

    // Mode 4 Pemain (4 Sudut Layar persis seperti Figma)
    final isP0 = controller.grabbingPlayer == 0; // Kiri Atas
    final isP1 = controller.grabbingPlayer == 1; // Kanan Atas
    final isP2 = controller.grabbingPlayer == 2; // Kiri Bawah
    final isP3 = controller.grabbingPlayer == 3; // Kanan Bawah

    return [
      // P1: Kiri Atas (Group 5 - Hitam/Cokelat Tua, rotasi 159.08 deg)
      AnimatedPositioned(
        key: const ValueKey('paw_4p_tl'),
        duration: Duration(milliseconds: isP0 ? 130 : 260),
        curve: isP0 ? Curves.easeOutBack : Curves.easeInOutCubic,
        left: isP0 ? centerX - (70 * scale) : -38 * scale,
        top: isP0 ? centerY - (175 * scale) : -235 * scale,
        width: pawW,
        height: pawH,
        child: IgnorePointer(
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..rotateZ(159.08 * math.pi / 180)
              ..scaleByDouble(-1.0, 1.0, 1.0, 1.0),
            child: SvgPicture.asset(
              'assets/svg/hs_paw_tl.svg',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),

      // P2: Kanan Atas (Group 8 - Abu-abu Tua, rotasi -158.79 deg)
      AnimatedPositioned(
        key: const ValueKey('paw_4p_tr'),
        duration: Duration(milliseconds: isP1 ? 130 : 260),
        curve: isP1 ? Curves.easeOutBack : Curves.easeInOutCubic,
        left: isP1 ? centerX + (70 * scale) : w - pawW + (38 * scale),
        top: isP1 ? centerY - (175 * scale) : -235 * scale,
        width: pawW,
        height: pawH,
        child: IgnorePointer(
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..rotateZ(-158.79 * math.pi / 180)
              ..scaleByDouble(-1.0, 1.0, 1.0, 1.0),
            child: SvgPicture.asset(
              'assets/svg/hs_paw_tr.svg',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),

      // P3: Kiri Bawah (Group 2 - Oranye Cokelat, rotasi 22.9 deg)
      AnimatedPositioned(
        key: const ValueKey('paw_4p_bl'),
        duration: Duration(milliseconds: isP2 ? 130 : 260),
        curve: isP2 ? Curves.easeOutBack : Curves.easeInOutCubic,
        left: isP2 ? centerX - (70 * scale) : -38 * scale,
        top: isP2 ? centerY + (175 * scale) : h - pawH + (235 * scale),
        width: pawW,
        height: pawH,
        child: IgnorePointer(
          child: Transform.rotate(
            angle: 22.9 * math.pi / 180,
            child: SvgPicture.asset(
              'assets/svg/hs_paw_bl.svg',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),

      // P4: Kanan Bawah (Group 4 - Putih, rotasi -23.33 deg)
      AnimatedPositioned(
        key: const ValueKey('paw_4p_br'),
        duration: Duration(milliseconds: isP3 ? 130 : 260),
        curve: isP3 ? Curves.easeOutBack : Curves.easeInOutCubic,
        left: isP3 ? centerX + (70 * scale) : w - pawW + (38 * scale),
        top: isP3 ? centerY + (175 * scale) : h - pawH + (235 * scale),
        width: pawW,
        height: pawH,
        child: IgnorePointer(
          child: Transform.rotate(
            angle: -23.33 * math.pi / 180,
            child: SvgPicture.asset(
              'assets/svg/hs_paw_br.svg',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildPlayerButtons({
    required HandSlapController controller,
    required double w,
    required double h,
    required double scale,
  }) {
    final btnW = 186.0 * scale;
    final btnH = 112.0 * scale;

    if (controller.playerMode == 2) {
      return [
        // Pemain 1 (Atas Tengah) - Diputar 180 derajat untuk duduk berhadapan
        Positioned(
          top: MediaQuery.paddingOf(context).top + 8,
          left: (w - btnW) / 2,
          width: btnW,
          height: btnH + 36,
          child: RotatedBox(
            quarterTurns: 2,
            child: _PlayerTapStation(
              playerIndex: 0,
              assetPath: 'assets/svg/hs_btn_red.svg',
              accentColor: const Color(0xFFE5484D),
              flipButtonSvg: false,
              score: controller.scoreOf(0),
              targetScore: controller.targetScore,
              isFrozen: controller.isPlayerFrozen(0),
              isRoundWinner: controller.grabbingPlayer == 0,
              onTap: () => controller.onPlayerTap(0),
            ),
          ),
        ),

        // Pemain 2 (Bawah Tengah)
        Positioned(
          bottom: MediaQuery.paddingOf(context).bottom + 8,
          left: (w - btnW) / 2,
          width: btnW,
          height: btnH + 36,
          child: _PlayerTapStation(
            playerIndex: 1,
            assetPath: 'assets/svg/hs_btn_yellow.svg',
            accentColor: const Color(0xFFF9B949),
            flipButtonSvg: false,
            score: controller.scoreOf(1),
            targetScore: controller.targetScore,
            isFrozen: controller.isPlayerFrozen(1),
            isRoundWinner: controller.grabbingPlayer == 1,
            onTap: () => controller.onPlayerTap(1),
          ),
        ),
      ];
    }

    // Mode 4 Pemain: 4 Sudut Layar (Kiri Atas, Kanan Atas, Kiri Bawah, Kanan Bawah)
    return [
      // P1: Kiri Atas (Merah - Group 26) - Diputar 180 derajat
      Positioned(
        left: -6 * scale,
        top: -4 * scale,
        width: btnW,
        height: btnH + 36,
        child: RotatedBox(
          quarterTurns: 2,
          child: _PlayerTapStation(
            playerIndex: 0,
            assetPath: 'assets/svg/hs_btn_red.svg',
            accentColor: const Color(0xFFE5484D),
            flipButtonSvg: false,
            score: controller.scoreOf(0),
            targetScore: controller.targetScore,
            isFrozen: controller.isPlayerFrozen(0),
            isRoundWinner: controller.grabbingPlayer == 0,
            onTap: () => controller.onPlayerTap(0),
          ),
        ),
      ),

      // P2: Kanan Atas (Hijau - Group 27) - Diputar 180 derajat
      Positioned(
        right: -6 * scale,
        top: -4 * scale,
        width: btnW,
        height: btnH + 36,
        child: RotatedBox(
          quarterTurns: 2,
          child: _PlayerTapStation(
            playerIndex: 1,
            assetPath: 'assets/svg/hs_btn_green.svg',
            accentColor: const Color(0xFF4CC38A),
            flipButtonSvg: true,
            score: controller.scoreOf(1),
            targetScore: controller.targetScore,
            isFrozen: controller.isPlayerFrozen(1),
            isRoundWinner: controller.grabbingPlayer == 1,
            onTap: () => controller.onPlayerTap(1),
          ),
        ),
      ),

      // P3: Kiri Bawah (Biru - Group 23)
      Positioned(
        left: -6 * scale,
        bottom: -4 * scale,
        width: btnW,
        height: btnH + 36,
        child: _PlayerTapStation(
          playerIndex: 2,
          assetPath: 'assets/svg/hs_btn_blue.svg',
          accentColor: const Color(0xFF3E63DD),
          flipButtonSvg: true,
          score: controller.scoreOf(2),
          targetScore: controller.targetScore,
          isFrozen: controller.isPlayerFrozen(2),
          isRoundWinner: controller.grabbingPlayer == 2,
          onTap: () => controller.onPlayerTap(2),
        ),
      ),

      // P4: Kanan Bawah (Kuning - Group 22)
      Positioned(
        right: -6 * scale,
        bottom: -4 * scale,
        width: btnW,
        height: btnH + 36,
        child: _PlayerTapStation(
          playerIndex: 3,
          assetPath: 'assets/svg/hs_btn_yellow.svg',
          accentColor: const Color(0xFFF9B949),
          flipButtonSvg: false,
          score: controller.scoreOf(3),
          targetScore: controller.targetScore,
          isFrozen: controller.isPlayerFrozen(3),
          isRoundWinner: controller.grabbingPlayer == 3,
          onTap: () => controller.onPlayerTap(3),
        ),
      ),
    ];
  }

  Widget _buildSideControls(
    BuildContext context,
    HandSlapController controller,
    double h,
  ) {
    return Positioned(
      left: ClaySpace.s12,
      top: (h / 2) - 24,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClayPressable(
            onTap: () {
              controller.stopTimers();
              Navigator.of(context).maybePop();
            },
            semanticLabel: HandSlapStrings.backToHome,
            builder: (context, pressed) {
              return ClaySurface(
                color: ClayColors.navy,
                shadowColor: const Color(0xFF0A0D18),
                radius: ClayRadius.pill,
                pressed: pressed,
                width: 44,
                height: 44,
                child: const Center(
                  child: Icon(
                    Icons.arrow_back_rounded,
                    color: ClayColors.white,
                    size: 20,
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: ClaySpace.s8),
          ClayPressable(
            onTap: () {
              final nextMode = controller.playerMode == 4 ? 2 : 4;
              controller.setPlayerMode(nextMode);
            },
            semanticLabel: controller.playerMode == 2
                ? HandSlapStrings.mode2Players
                : HandSlapStrings.mode4Players,
            builder: (context, pressed) {
              return ClaySurface(
                color: ClayColors.navy,
                shadowColor: const Color(0xFF0A0D18),
                radius: ClayRadius.pill,
                pressed: pressed,
                padding: const EdgeInsets.symmetric(
                  horizontal: ClaySpace.s12,
                  vertical: ClaySpace.s10,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.people_alt_rounded,
                      color: ClayColors.primary,
                      size: 16,
                    ),
                    const SizedBox(width: ClaySpace.s6),
                    Text(
                      controller.playerMode == 2
                          ? HandSlapStrings.mode2Players
                          : HandSlapStrings.mode4Players,
                      style: ClayText.caption.copyWith(
                        color: ClayColors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWinnerOverlay(
    BuildContext context,
    HandSlapController controller,
  ) {
    final winnerNumber = (controller.winnerIndex ?? 0) + 1;

    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0xB30D1326),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ClaySurface(
              color: ClayColors.navy,
              shadowColor: const Color(0xFF080C18),
              radius: ClayRadius.lg,
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: ClayColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.emoji_events_rounded,
                      color: ClayColors.navy,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: ClaySpace.s16),
                  Text(
                    HandSlapStrings.winnerTitle(winnerNumber),
                    style: ClayText.headline.copyWith(color: ClayColors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s8),
                  Text(
                    HandSlapStrings.winnerSubtitle(controller.targetScore),
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFB7C4E0),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _ModeChipButton(
                        label: HandSlapStrings.mode2Players,
                        selected: controller.playerMode == 2,
                        onTap: () => controller.setPlayerMode(2),
                      ),
                      const SizedBox(width: ClaySpace.s10),
                      _ModeChipButton(
                        label: HandSlapStrings.mode4Players,
                        selected: controller.playerMode == 4,
                        onTap: () => controller.setPlayerMode(4),
                      ),
                    ],
                  ),
                  const SizedBox(height: ClaySpace.s20),
                  Row(
                    children: [
                      Expanded(
                        child: ClayPressable(
                          onTap: () {
                            controller.stopTimers();
                            Navigator.of(context).maybePop();
                          },
                          semanticLabel: HandSlapStrings.backToHome,
                          builder: (context, pressed) {
                            return ClaySurface(
                              color: const Color(0xFF283352),
                              shadowColor: const Color(0xFF0A0E1B),
                              radius: ClayRadius.md,
                              pressed: pressed,
                              padding: const EdgeInsets.symmetric(
                                vertical: ClaySpace.s14,
                              ),
                              child: Center(
                                child: Text(
                                  HandSlapStrings.backToHome,
                                  style: ClayText.button.copyWith(
                                    color: ClayColors.white,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: ClaySpace.s12),
                      Expanded(
                        child: ClayPressable(
                          onTap: controller.resetGame,
                          semanticLabel: HandSlapStrings.playAgain,
                          builder: (context, pressed) {
                            return ClaySurface(
                              color: ClayColors.primary,
                              shadowColor: ClayColors.amberDeep,
                              radius: ClayRadius.md,
                              pressed: pressed,
                              padding: const EdgeInsets.symmetric(
                                vertical: ClaySpace.s14,
                              ),
                              child: Center(
                                child: Text(
                                  HandSlapStrings.playAgain,
                                  style: ClayText.button.copyWith(
                                    color: ClayColors.navy,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlayerTapStation extends StatelessWidget {
  const _PlayerTapStation({
    required this.playerIndex,
    required this.assetPath,
    required this.accentColor,
    required this.flipButtonSvg,
    required this.score,
    required this.targetScore,
    required this.isFrozen,
    required this.isRoundWinner,
    required this.onTap,
  });

  final int playerIndex;
  final String assetPath;
  final Color accentColor;
  final bool flipButtonSvg;
  final int score;
  final int targetScore;
  final bool isFrozen;
  final bool isRoundWinner;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final playerNum = playerIndex + 1;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => onTap(),
      child: Semantics(
        button: true,
        label:
            '${HandSlapStrings.playerFullName(playerNum)}, skor $score dari $targetScore',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Baris Skor & Status Penalti/Poin
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isFrozen
                    ? const Color(0xFFE5484D)
                    : isRoundWinner
                    ? const Color(0xFF2EA043)
                    : const Color(0xCC151B2E),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: isFrozen
                      ? Colors.white
                      : accentColor.withValues(alpha: 0.85),
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isFrozen) ...[
                    const Icon(
                      Icons.ac_unit_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      HandSlapStrings.falseStartBadge,
                      style: ClayText.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ] else if (isRoundWinner) ...[
                    const Icon(
                      Icons.bolt_rounded,
                      color: Colors.white,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      HandSlapStrings.roundWonBadge,
                      style: ClayText.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ] else ...[
                    Text(
                      '${HandSlapStrings.playerLabel(playerNum)}  •  $score/$targetScore',
                      style: ClayText.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 4),

            // Tombol SVG dari Figma
            Expanded(
              child: AnimatedOpacity(
                opacity: isFrozen ? 0.45 : 1.0,
                duration: const Duration(milliseconds: 150),
                child: Transform.flip(
                  flipX: flipButtonSvg,
                  child: SvgPicture.asset(
                    assetPath,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeChipButton extends StatelessWidget {
  const _ModeChipButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpace.s16,
          vertical: ClaySpace.s8,
        ),
        decoration: BoxDecoration(
          color: selected ? ClayColors.primary : const Color(0xFF232D4B),
          borderRadius: BorderRadius.circular(ClayRadius.pill),
          border: Border.all(
            color: selected ? ClayColors.white : const Color(0xFF3E4C73),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: ClayText.caption.copyWith(
            color: selected ? ClayColors.navy : ClayColors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

