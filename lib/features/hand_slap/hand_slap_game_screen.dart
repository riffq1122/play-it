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

class HandSlapGameScreen extends StatefulWidget {
  const HandSlapGameScreen({
    super.key,
    this.playerMode = 2,
    this.targetScore = 5,
  })  : assert(playerMode == 2 || playerMode == 3 || playerMode == 4),
        assert(targetScore == 5 || targetScore == 7 || targetScore == 10);

  /// Jumlah pemain: 2 (atas vs bawah), 3 (kiri bawah, kanan bawah, kiri atas),
  /// atau 4 (empat sudut).
  final int playerMode;

  /// Target skor kemenangan (5, 7, atau 10, default 5).
  final int targetScore;

  @override
  State<HandSlapGameScreen> createState() => _HandSlapGameScreenState();
}

/// Slot posisi sudut layar pada mode 3/4 pemain.
const int _slotTL = 0;
const int _slotTR = 1;
const int _slotBL = 2;
const int _slotBR = 3;

/// Mengembalikan indeks pemain yang menempati [slot] pada [mode] (3 atau 4),
/// atau null jika slot tersebut kosong.
/// Mode 3: pemain 0 = Kiri Bawah, pemain 1 = Kanan Bawah, pemain 2 = Kiri Atas.
int? _playerAtSlot(int mode, int slot) {
  if (mode == 4) return slot;
  switch (slot) {
    case _slotBL:
      return 0;
    case _slotBR:
      return 1;
    case _slotTL:
      return 2;
    default:
      return null;
  }
}

/// Kebalikan dari [_playerAtSlot]: slot sudut milik [player].
int _slotOfPlayer(int mode, int player) {
  if (mode == 4) return player;
  return const [_slotBL, _slotBR, _slotTL][player];
}

String _modeLabel(int mode) => '$mode Pemain';

class _HandSlapGameScreenState extends State<HandSlapGameScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = context.read<HandSlapController>();
      controller.setPlayerMode(widget.playerMode);
      controller.setTargetScore(widget.targetScore);
      controller.resetGame();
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

                    // 2. Ikan Oranye (ikut terbawa cakar pemenang secara perlahan & muncul halus dari bawah setelah jeda)
                    _buildFish(
                      controller: controller,
                      w: w,
                      h: h,
                      scale: scale,
                    ),

                    // 3. Efek Bintang menyebar & berputar saat ikan tertangkap
                    Positioned(
                      left: (w - 180 * scale) / 2,
                      top: (h - 180 * scale) / 2,
                      width: 180 * scale,
                      height: 180 * scale,
                      child: IgnorePointer(
                        child: _BurstingStarsEffect(
                          burstId: controller.starBurstId,
                          scale: scale,
                        ),
                      ),
                    ),

                    // 4. Cakar Kucing (AnimatedPositioned) dengan maxReachGrab vs maxReachBlocked
                    ..._buildPaws(
                      controller: controller,
                      w: w,
                      h: h,
                      scale: scale,
                    ),

                    // 5. Jaring Laba-laba (Group 14) di atas ikan hanya saat Fase Bersiap (isWaiting)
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

                    // 6. Kontrol HUD Samping (Back & Mode 2P/4P)
                    _buildSideControls(context, controller, h),

                    // 7. Tombol Tap Pemain & Indikator Poin (di urutan atas Stack agar tidak pernah tertutup widget lain)
                    ..._buildPlayerButtons(
                      controller: controller,
                      w: w,
                      h: h,
                      scale: scale,
                    ),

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

  /// Menghitung vektor perpindahan cakar pemenang (dari posisi maxReachGrab di tengah ke posisi awal)
  /// agar ikan menempel pada cakar dan bergerak seirama sampai ke sisi pemenang.
  Offset _winnerCarryDelta({
    required int playerMode,
    required int winnerPlayer,
    required double w,
    required double h,
    required double scale,
  }) {
    final pawW = 148.0 * scale;
    final pawH = 480.0 * scale;
    final centerX = (w - pawW) / 2;
    final centerY = (h - pawH) / 2;

    if (playerMode == 2) {
      final maxReachGrabOffset = 195.0 * scale;
      if (winnerPlayer == 0) {
        final grabTop = centerY - maxReachGrabOffset;
        final idleTop = -pawH * 0.62;
        return Offset(0, idleTop - grabTop);
      } else {
        final grabTop = centerY + maxReachGrabOffset;
        final idleTop = h - pawH * 0.38;
        return Offset(0, idleTop - grabTop);
      }
    }

    final maxReachGrabX = 70.0 * scale;
    final maxReachGrabY = 175.0 * scale;

    switch (_slotOfPlayer(playerMode, winnerPlayer)) {
      case 0: // Kiri Atas
        return Offset(
          (-38 * scale) - (centerX - maxReachGrabX),
          (-235 * scale) - (centerY - maxReachGrabY),
        );
      case 1: // Kanan Atas
        return Offset(
          (w - pawW + 38 * scale) - (centerX + maxReachGrabX),
          (-235 * scale) - (centerY - maxReachGrabY),
        );
      case 2: // Kiri Bawah
        return Offset(
          (-38 * scale) - (centerX - maxReachGrabX),
          (h - pawH + 235 * scale) - (centerY + maxReachGrabY),
        );
      case 3: // Kanan Bawah
      default:
        return Offset(
          (w - pawW + 38 * scale) - (centerX + maxReachGrabX),
          (h - pawH + 235 * scale) - (centerY + maxReachGrabY),
        );
    }
  }

  Widget _buildFish({
    required HandSlapController controller,
    required double w,
    required double h,
    required double scale,
  }) {
    final fishW = 150.5 * scale;
    final fishH = 81.47 * scale;
    final centerLeft = (w - fishW) / 2;
    final centerTop = (h - fishH) / 2;

    final phase = controller.fishPhase;
    final winner = controller.grabbingPlayer;

    double targetLeft = centerLeft;
    double targetTop = centerTop;
    Duration posDuration = HandSlapController.fishEmergeDuration;
    Curve posCurve = Curves.easeOutBack;
    double opacity = 1.0;

    if ((phase == FishPhase.carriedToWinner ||
            phase == FishPhase.hiddenDuringPause) &&
        winner != null) {
      final delta = _winnerCarryDelta(
        playerMode: controller.playerMode,
        winnerPlayer: winner,
        w: w,
        h: h,
        scale: scale,
      );
      targetLeft = centerLeft + delta.dx;
      targetTop = centerTop + delta.dy;
      posDuration = phase == FishPhase.carriedToWinner
          ? HandSlapController.carryFishRetractDuration
          : Duration.zero;
      posCurve = Curves.easeInOutCubic;
      opacity = phase == FishPhase.hiddenDuringPause ? 0.0 : 1.0;
    } else if (phase == FishPhase.hiddenDuringPause) {
      targetLeft = centerLeft;
      targetTop = centerTop + (110 * scale);
      posDuration = Duration.zero;
      opacity = 0.0;
    } else if (phase == FishPhase.spawningFromBottom) {
      targetLeft = centerLeft;
      targetTop = centerTop + (110 * scale);
      posDuration = Duration.zero;
      opacity = 0.0;
    } else if (phase == FishPhase.grabbedAtCenter) {
      targetLeft = centerLeft;
      targetTop = centerTop;
      posDuration = const Duration(milliseconds: 120);
      posCurve = Curves.easeOut;
    }

    return AnimatedPositioned(
      key: const ValueKey('hs_fish_positioned'),
      duration: posDuration,
      curve: posCurve,
      left: targetLeft,
      top: targetTop,
      width: fishW,
      height: fishH,
      child: IgnorePointer(
        child: AnimatedOpacity(
          opacity: opacity,
          duration:
              (phase == FishPhase.spawningFromBottom ||
                  phase == FishPhase.hiddenDuringPause)
              ? const Duration(milliseconds: 120)
              : const Duration(milliseconds: 180),
          child: AnimatedScale(
            scale: phase == FishPhase.grabbedAtCenter ? 1.12 : 1.0,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutBack,
            child: SvgPicture.asset(
              'assets/svg/hs_fish.svg',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSinglePaw({
    required Key key,
    required PawState state,
    required double idleLeft,
    required double idleTop,
    required double maxReachBlockedLeft,
    required double maxReachBlockedTop,
    required double maxReachGrabLeft,
    required double maxReachGrabTop,
    required double pawW,
    required double pawH,
    required double scale,
    required Widget pawArt,
  }) {
    final double left;
    final double top;
    final Duration duration;
    final Curve curve;

    switch (state) {
      case PawState.extendingToWeb:
        // Saat isWaiting: cakar memanjang HANYA sampai tepi luar jaring (maxReachBlocked)
        left = maxReachBlockedLeft;
        top = maxReachBlockedTop;
        duration = HandSlapController.extendToWebDuration;
        curve = Curves.easeOutCubic;
      case PawState.shakingAtWeb:
        // Berhenti tepat di tepi luar jaring sambil bergetar cepat kiri-kanan
        left = maxReachBlockedLeft;
        top = maxReachBlockedTop;
        duration = const Duration(milliseconds: 40);
        curve = Curves.linear;
      case PawState.retractingSlowly:
        // Ditarik balik LEBIH LAMBAT dari tarikan normal (penalti)
        left = idleLeft;
        top = idleTop;
        duration = HandSlapController.slowRetractDuration;
        curve = Curves.easeInOutCubic;
      case PawState.grabbingFish:
        // Saat isGrabTime: cakar memanjang penuh sampai ikan (maxReachGrab)
        left = maxReachGrabLeft;
        top = maxReachGrabTop;
        duration = HandSlapController.grabExtendDuration;
        curve = Curves.easeOutBack;
      case PawState.missingFish:
        // Kalah cepat: cakar tetap memanjang ke tengah tetapi luput
        left = maxReachGrabLeft;
        top = maxReachGrabTop;
        duration = HandSlapController.grabExtendDuration;
        curve = Curves.easeOutCubic;
      case PawState.retractingWithFish:
        // Membawa ikan kembali secara perlahan ke sisi pemenang (1350ms)
        left = idleLeft;
        top = idleTop;
        duration = HandSlapController.carryFishRetractDuration;
        curve = Curves.easeInOutCubic;
      case PawState.idle:
        left = idleLeft;
        top = idleTop;
        duration = HandSlapController.normalRetractDuration;
        curve = Curves.easeInOutCubic;
    }

    return AnimatedPositioned(
      key: key,
      duration: duration,
      curve: curve,
      left: left,
      top: top,
      width: pawW,
      height: pawH,
      child: IgnorePointer(
        child: _PawShakeEffect(
          isShaking: state == PawState.shakingAtWeb,
          scale: scale,
          child: pawArt,
        ),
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
    final pawHalfH = pawH / 2.0; // 240 * scale (jarak pusat widget cakar ke ujung kuku)
    final centerX = (w - pawW) / 2;
    final centerY = (h - pawH) / 2;

    // Radius jaring laba-laba = (250 / 2) * scale = 125 * scale.
    // Dikurangi sedikit margin (7 * scale) agar ujung kuku cakar tepat menempel
    // di tepi luar jaring (radius 118 * scale dari pusat) tanpa menembus ke dalam jaring.
    final webRadius = 125.0 * scale;
    final blockedTipRadius = webRadius - (7.0 * scale); // 118 * scale dari pusat jaring

    if (controller.playerMode == 2) {
      // Jarak pusat cakar dari pusat layar:
      // - maxReachGrab: ujung cakar sampai ke ikan di tengah (195 * scale)
      // - maxReachBlocked: ujung cakar berhenti di tepi luar jaring (pawHalfH + blockedTipRadius = 358 * scale)
      final maxReachGrabOffset = 195.0 * scale;
      final maxReachBlockedOffset = pawHalfH + blockedTipRadius; // 358 * scale

      final topIdle = -pawH * 0.62;
      final bottomIdle = h - pawH * 0.38;

      final topBlocked = math.max(
        topIdle + (36.0 * scale),
        centerY - maxReachBlockedOffset,
      );
      final bottomBlocked = math.min(
        bottomIdle - (36.0 * scale),
        centerY + maxReachBlockedOffset,
      );

      return [
        // Pemain 1 (Atas Tengah) - menghadap ke bawah (180 derajat)
        _buildSinglePaw(
          key: const ValueKey('paw_2p_top'),
          state: controller.pawStateOf(0),
          idleLeft: centerX,
          idleTop: topIdle,
          maxReachBlockedLeft: centerX,
          maxReachBlockedTop: topBlocked,
          maxReachGrabLeft: centerX,
          maxReachGrabTop: centerY - maxReachGrabOffset,
          pawW: pawW,
          pawH: pawH,
          scale: scale,
          pawArt: Transform.rotate(
            angle: math.pi,
            child: SvgPicture.asset(
              'assets/svg/hs_paw_tl.svg',
              fit: BoxFit.contain,
            ),
          ),
        ),

        // Pemain 2 (Bawah Tengah) - menghadap ke atas (0 derajat)
        _buildSinglePaw(
          key: const ValueKey('paw_2p_bottom'),
          state: controller.pawStateOf(1),
          idleLeft: centerX,
          idleTop: bottomIdle,
          maxReachBlockedLeft: centerX,
          maxReachBlockedTop: bottomBlocked,
          maxReachGrabLeft: centerX,
          maxReachGrabTop: centerY + maxReachGrabOffset,
          pawW: pawW,
          pawH: pawH,
          scale: scale,
          pawArt: SvgPicture.asset(
            'assets/svg/hs_paw_br.svg',
            fit: BoxFit.contain,
          ),
        ),
      ];
    }

    // Mode 4 Pemain (4 Sudut Layar pada sudut diagonal ~22.5 derajat dari vertikal):
    // - maxReachGrab: ujung cakar memanjang sampai ke ikan di tengah
    final maxReachGrabX = 70.0 * scale;
    final maxReachGrabY = 175.0 * scale;

    // - maxReachBlocked: ujung cakar berhenti tepat di tepi luar jaring (radius 118 * scale dari pusat)
    const diagAngle = 22.5 * math.pi / 180.0;
    final tipToCenterX = pawHalfH * math.sin(diagAngle);
    final tipToCenterY = pawHalfH * math.cos(diagAngle);
    final webEdgeX = blockedTipRadius * math.sin(diagAngle);
    final webEdgeY = blockedTipRadius * math.cos(diagAngle);

    final maxReachBlockedX = tipToCenterX + webEdgeX; // ~137 * scale
    final maxReachBlockedY = tipToCenterY + webEdgeY; // ~331 * scale

    final idleLeftTL = -38.0 * scale;
    final idleLeftTR = w - pawW + (38.0 * scale);
    final idleTopTop = -235.0 * scale;
    final idleTopBottom = h - pawH + (235.0 * scale);

    final blockedLeftTL = math.max(
      idleLeftTL + (18.0 * scale),
      centerX - maxReachBlockedX,
    );
    final blockedLeftTR = math.min(
      idleLeftTR - (18.0 * scale),
      centerX + maxReachBlockedX,
    );
    final blockedTopTop = math.max(
      idleTopTop + (36.0 * scale),
      centerY - maxReachBlockedY,
    );
    final blockedTopBottom = math.min(
      idleTopBottom - (36.0 * scale),
      centerY + maxReachBlockedY,
    );

    final mode = controller.playerMode;
    final pTL = _playerAtSlot(mode, _slotTL);
    final pTR = _playerAtSlot(mode, _slotTR);
    final pBL = _playerAtSlot(mode, _slotBL);
    final pBR = _playerAtSlot(mode, _slotBR);

    return [
      // P1: Kiri Atas (Group 5 - Hitam/Cokelat Tua, rotasi 159.08 deg)
      if (pTL != null)
      _buildSinglePaw(
        key: const ValueKey('paw_4p_tl'),
        state: controller.pawStateOf(pTL),
        idleLeft: idleLeftTL,
        idleTop: idleTopTop,
        maxReachBlockedLeft: blockedLeftTL,
        maxReachBlockedTop: blockedTopTop,
        maxReachGrabLeft: centerX - maxReachGrabX,
        maxReachGrabTop: centerY - maxReachGrabY,
        pawW: pawW,
        pawH: pawH,
        scale: scale,
        pawArt: Transform(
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

      // P2: Kanan Atas (Group 8 - Abu-abu Tua, rotasi -158.79 deg)
      if (pTR != null)
      _buildSinglePaw(
        key: const ValueKey('paw_4p_tr'),
        state: controller.pawStateOf(pTR),
        idleLeft: idleLeftTR,
        idleTop: idleTopTop,
        maxReachBlockedLeft: blockedLeftTR,
        maxReachBlockedTop: blockedTopTop,
        maxReachGrabLeft: centerX + maxReachGrabX,
        maxReachGrabTop: centerY - maxReachGrabY,
        pawW: pawW,
        pawH: pawH,
        scale: scale,
        pawArt: Transform(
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

      // P3: Kiri Bawah (Group 2 - Oranye Cokelat, rotasi 22.9 deg)
      if (pBL != null)
      _buildSinglePaw(
        key: const ValueKey('paw_4p_bl'),
        state: controller.pawStateOf(pBL),
        idleLeft: idleLeftTL,
        idleTop: idleTopBottom,
        maxReachBlockedLeft: blockedLeftTL,
        maxReachBlockedTop: blockedTopBottom,
        maxReachGrabLeft: centerX - maxReachGrabX,
        maxReachGrabTop: centerY + maxReachGrabY,
        pawW: pawW,
        pawH: pawH,
        scale: scale,
        pawArt: Transform.rotate(
          angle: 22.9 * math.pi / 180,
          child: SvgPicture.asset(
            'assets/svg/hs_paw_bl.svg',
            fit: BoxFit.contain,
          ),
        ),
      ),

      // P4: Kanan Bawah (Group 4 - Putih, rotasi -23.33 deg)
      if (pBR != null)
      _buildSinglePaw(
        key: const ValueKey('paw_4p_br'),
        state: controller.pawStateOf(pBR),
        idleLeft: idleLeftTR,
        idleTop: idleTopBottom,
        maxReachBlockedLeft: blockedLeftTR,
        maxReachBlockedTop: blockedTopBottom,
        maxReachGrabLeft: centerX + maxReachGrabX,
        maxReachGrabTop: centerY + maxReachGrabY,
        pawW: pawW,
        pawH: pawH,
        scale: scale,
        pawArt: Transform.rotate(
          angle: -23.33 * math.pi / 180,
          child: SvgPicture.asset(
            'assets/svg/hs_paw_br.svg',
            fit: BoxFit.contain,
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
          key: const ValueKey('pos_btn_2p_0'),
          top: MediaQuery.paddingOf(context).top + 8,
          left: (w - btnW) / 2,
          width: btnW,
          height: btnH,
          child: RotatedBox(
            quarterTurns: 2,
            child: _PlayerTapStation(
              key: const ValueKey('tap_station_2p_0'),
              playerIndex: 0,
              assetPath: 'assets/svg/hs_btn_red.svg',
              flipButtonSvg: false,
              scale: scale,
              onTap: () => controller.onPlayerTap(0),
            ),
          ),
        ),

        // Pemain 2 (Bawah Tengah)
        Positioned(
          key: const ValueKey('pos_btn_2p_1'),
          bottom: MediaQuery.paddingOf(context).bottom + 8,
          left: (w - btnW) / 2,
          width: btnW,
          height: btnH,
          child: _PlayerTapStation(
            key: const ValueKey('tap_station_2p_1'),
            playerIndex: 1,
            assetPath: 'assets/svg/hs_btn_yellow.svg',
            flipButtonSvg: false,
            scale: scale,
            onTap: () => controller.onPlayerTap(1),
          ),
        ),
      ];
    }

    // Mode 3 & 4 Pemain: sudut layar (mode 3 tidak memakai slot Kanan Atas)
    final mode = controller.playerMode;
    final pTL = _playerAtSlot(mode, _slotTL);
    final pTR = _playerAtSlot(mode, _slotTR);
    final pBL = _playerAtSlot(mode, _slotBL);
    final pBR = _playerAtSlot(mode, _slotBR);
    return [
      // Slot Kiri Atas (Merah - Group 26) - Diputar 180 derajat
      if (pTL != null)
        Positioned(
          key: const ValueKey('pos_btn_4p_0'),
          left: 0,
          top: MediaQuery.paddingOf(context).top + 4,
          width: btnW,
          height: btnH,
          child: RotatedBox(
            quarterTurns: 2,
            child: _PlayerTapStation(
              key: const ValueKey('tap_station_4p_0'),
              playerIndex: pTL,
              assetPath: 'assets/svg/hs_btn_red.svg',
              flipButtonSvg: false,
              scale: scale,
              onTap: () => controller.onPlayerTap(pTL),
            ),
          ),
        ),

      // Slot Kanan Atas (Hijau - Group 27) - Diputar 180 derajat
      if (pTR != null)
        Positioned(
          key: const ValueKey('pos_btn_4p_1'),
          right: 0,
          top: MediaQuery.paddingOf(context).top + 4,
          width: btnW,
          height: btnH,
          child: RotatedBox(
            quarterTurns: 2,
            child: _PlayerTapStation(
              key: const ValueKey('tap_station_4p_1'),
              playerIndex: pTR,
              assetPath: 'assets/svg/hs_btn_green.svg',
              flipButtonSvg: true,
              scale: scale,
              onTap: () => controller.onPlayerTap(pTR),
            ),
          ),
        ),

      // Slot Kiri Bawah (Biru - Group 23)
      if (pBL != null)
        Positioned(
          key: const ValueKey('pos_btn_4p_2'),
          left: 0,
          bottom: MediaQuery.paddingOf(context).bottom + 4,
          width: btnW,
          height: btnH,
          child: _PlayerTapStation(
            key: const ValueKey('tap_station_4p_2'),
            playerIndex: pBL,
            assetPath: 'assets/svg/hs_btn_blue.svg',
            flipButtonSvg: true,
            scale: scale,
            onTap: () => controller.onPlayerTap(pBL),
          ),
        ),

      // Slot Kanan Bawah (Kuning - Group 22)
      if (pBR != null)
        Positioned(
          key: const ValueKey('pos_btn_4p_3'),
          right: 0,
          bottom: MediaQuery.paddingOf(context).bottom + 4,
          width: btnW,
          height: btnH,
          child: _PlayerTapStation(
            key: const ValueKey('tap_station_4p_3'),
            playerIndex: pBR,
            assetPath: 'assets/svg/hs_btn_yellow.svg',
            flipButtonSvg: false,
            scale: scale,
            onTap: () => controller.onPlayerTap(pBR),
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
              final nextMode = controller.playerMode == 4 ? 2 : controller.playerMode + 1;
              controller.setPlayerMode(nextMode);
            },
            semanticLabel: _modeLabel(controller.playerMode),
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
                      _modeLabel(controller.playerMode),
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
                        label: _modeLabel(3),
                        selected: controller.playerMode == 3,
                        onTap: () => controller.setPlayerMode(3),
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

/// Efek getaran cepat kiri-kanan (tanpa tanda seru) saat cakar mentok di tepi luar jaring.
class _PawShakeEffect extends StatefulWidget {
  const _PawShakeEffect({
    required this.isShaking,
    required this.scale,
    required this.child,
  });

  final bool isShaking;
  final double scale;
  final Widget child;

  @override
  State<_PawShakeEffect> createState() => _PawShakeEffectState();
}

class _PawShakeEffectState extends State<_PawShakeEffect>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 70),
    );
    if (widget.isShaking) {
      _shakeController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant _PawShakeEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isShaking && !oldWidget.isShaking) {
      _shakeController.repeat();
    } else if (!widget.isShaking && oldWidget.isShaking) {
      _shakeController.stop();
      _shakeController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeController,
      builder: (context, child) {
        if (!widget.isShaking) return child!;
        final dx =
            math.sin(_shakeController.value * 2 * math.pi) *
            (10.0 * widget.scale);
        return Transform.translate(
          offset: Offset(dx, 0),
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

/// Spesifikasi posisi awal & kecepatan putar tiap bintang dari `assets/svg/hs_stars.svg`.
class _StarSpec {
  const _StarSpec({
    required this.center,
    required this.turns,
  });

  /// Koordinat pusat bintang di dalam viewBox 180x180 `hs_stars.svg`.
  final Offset center;

  /// Jumlah putaran rotasi per bintang selama animasi menyebar.
  final double turns;
}

/// Efek bintang-bintang yang muncul dari lingkaran ikan, bergerak menyebar keluar
/// sambil berputar (rotasi per bintang), lalu mengecil dan memudar (fade out).
class _BurstingStarsEffect extends StatefulWidget {
  const _BurstingStarsEffect({
    required this.burstId,
    required this.scale,
  });

  final int burstId;
  final double scale;

  @override
  State<_BurstingStarsEffect> createState() => _BurstingStarsEffectState();
}

class _BurstingStarsEffectState extends State<_BurstingStarsEffect>
    with SingleTickerProviderStateMixin {
  static const List<_StarSpec> _stars = [
    _StarSpec(center: Offset(11.9, 103.3), turns: -1.4), // Star 8
    _StarSpec(center: Offset(132.0, 14.5), turns: 1.6), // Star 7
    _StarSpec(center: Offset(75.1, 11.2), turns: -1.3), // Star 6
    _StarSpec(center: Offset(29.6, 42.1), turns: 1.5), // Star 5
    _StarSpec(center: Offset(165.1, 54.6), turns: -1.7), // Star 4
    _StarSpec(center: Offset(168.1, 121.7), turns: 1.4), // Star 3
    _StarSpec(center: Offset(51.1, 153.9), turns: -1.5), // Star 2
    _StarSpec(center: Offset(121.9, 166.4), turns: 1.3), // Star 1
  ];

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
  }

  @override
  void didUpdateWidget(covariant _BurstingStarsEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.burstId != oldWidget.burstId && widget.burstId > 0) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (!_controller.isAnimating && _controller.value == 0.0) {
          return const SizedBox.shrink();
        }
        final t = _controller.value;
        final moveProgress = Curves.easeOutCubic.transform(t);
        final opacity = (1.0 - Curves.easeInQuad.transform(t)).clamp(0.0, 1.0);
        if (opacity <= 0.0) {
          return const SizedBox.shrink();
        }
        final starScale = 1.05 - (0.55 * t);
        final scale = widget.scale;
        const boxCenter = Offset(90.0, 90.0);
        const clipSize = 26.0;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            for (var i = 0; i < _stars.length; i++)
              Builder(
                builder: (context) {
                  final spec = _stars[i];
                  final radial = spec.center - boxCenter;
                  // Mulai dari dekat lingkaran ikan lalu menyebar keluar menjauhi pusat.
                  final startOffset = radial * 0.45 * scale;
                  final endOffset = radial * 1.45 * scale;
                  final currentOffset =
                      Offset.lerp(startOffset, endOffset, moveProgress)!;
                  final angle = t * spec.turns * 2 * math.pi;

                  return Positioned(
                    left: (boxCenter.dx - clipSize / 2) * scale,
                    top: (boxCenter.dy - clipSize / 2) * scale,
                    width: clipSize * scale,
                    height: clipSize * scale,
                    child: Opacity(
                      opacity: opacity,
                      child: Transform.translate(
                        offset: currentOffset,
                        child: Transform.rotate(
                          angle: angle,
                          child: Transform.scale(
                            scale: starScale,
                            child: ClipRect(
                              child: Stack(
                                clipBehavior: Clip.hardEdge,
                                children: [
                                  Positioned(
                                    left:
                                        -(spec.center.dx - clipSize / 2) *
                                        scale,
                                    top:
                                        -(spec.center.dy - clipSize / 2) *
                                        scale,
                                    width: 180 * scale,
                                    height: 180 * scale,
                                    child: SvgPicture.asset(
                                      'assets/svg/hs_stars.svg',
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

/// Tombol tap masing-masing pemain.
/// Menggunakan `Listener` dengan `onPointerDown` (bukan `GestureDetector`)
/// agar mendukung multi-touch penuh tanpa saling mengunci di Gesture Arena.
class _PlayerTapStation extends StatelessWidget {
  const _PlayerTapStation({
    super.key,
    required this.playerIndex,
    required this.assetPath,
    required this.flipButtonSvg,
    required this.scale,
    required this.onTap,
  });

  final int playerIndex;
  final String assetPath;
  final bool flipButtonSvg;
  final double scale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HandSlapController>();
    final score = controller.scoreOf(playerIndex);
    final targetScore = controller.targetScore;
    final isPenalized = controller.isPlayerPenalized(playerIndex);
    final isRoundWinner = controller.grabbingPlayer == playerIndex;
    final playerNum = playerIndex + 1;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (_) => onTap(),
      child: Semantics(
        button: true,
        label:
            '${HandSlapStrings.playerFullName(playerNum)}, skor $score dari $targetScore',
        child: AnimatedOpacity(
          opacity: isPenalized ? 0.65 : 1.0,
          duration: const Duration(milliseconds: 140),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Tombol SVG dari Figma (berisi kapsul skor hitam di samping lingkaran tombol)
              IgnorePointer(
                child: Transform.flip(
                  flipX: flipButtonSvg,
                  child: SvgPicture.asset(
                    assetPath,
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              // Teks Poin di dalam kapsul hitam di samping tombol
              Positioned(
                left: flipButtonSvg ? null : 4 * scale,
                right: flipButtonSvg ? 4 * scale : null,
                top: 25 * scale,
                width: 72 * scale,
                height: 60 * scale,
                child: IgnorePointer(
                  child: Center(
                    child: AnimatedScale(
                      scale: isRoundWinner ? 1.25 : 1.0,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutBack,
                      child: Text(
                        '$score',
                        key: ValueKey('player_${playerIndex}_score_$score'),
                        style: ClayText.headline.copyWith(
                          color: ClayColors.white,
                          fontSize: 26 * scale,
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                      ),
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
