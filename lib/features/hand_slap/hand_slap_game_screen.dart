import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/services/app_audio_service.dart';
import '../../core/strings/hand_slap_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_surface.dart';
import 'controllers/hand_slap_controller.dart';
import 'hand_slap_punishment.dart';
import 'hand_slap_result_screen.dart';

class HandSlapGameScreen extends StatefulWidget {
  const HandSlapGameScreen({
    super.key,
    this.playerMode = 2,
    this.targetScore = 5,
    this.isPunishmentActive,
    this.punishmentType = PunishmentType.tod,
  })  : assert(playerMode == 2 || playerMode == 3 || playerMode == 4),
        assert(targetScore == 5 || targetScore == 7 || targetScore == 10);

  /// Jumlah pemain: 2 (atas vs bawah), 3 (kiri bawah, kanan bawah, kiri atas),
  /// atau 4 (empat sudut).
  final int playerMode;

  /// Target skor kemenangan (5, 7, atau 10, default 5).
  final int targetScore;

  /// Status aktif/tidaknya tantangan hukuman yang dipilih di halaman Setup.
  final bool? isPunishmentActive;

  /// Jenis hukuman yang dipilih di halaman Setup.
  final PunishmentType punishmentType;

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

class _HandSlapGameScreenState extends State<HandSlapGameScreen> {
  bool _hasNavigatedToResult = false;
  HandSlapController? _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = context.read<HandSlapController>();
      _controller = controller;
      controller.setPlayerMode(widget.playerMode);
      controller.setTargetScore(widget.targetScore);
      if (widget.isPunishmentActive != null) {
        controller.setPunishmentActive(widget.isPunishmentActive!);
      }
      controller.setPunishmentType(widget.punishmentType);
      controller.resetGame();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller = Provider.of<HandSlapController>(context, listen: false);
  }

  @override
  void dispose() {
    _controller?.stopTimers();
    super.dispose();
  }

  void _navigateToResultIfNeeded(HandSlapController controller) {
    if (_hasNavigatedToResult) return;
    if (!controller.isGameOver || controller.winnerIndex == null) return;
    _hasNavigatedToResult = true;
    final effectivePunishmentActive =
        widget.isPunishmentActive ?? controller.isPunishmentActive;
    final effectivePunishmentType = controller.punishmentType;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => HandSlapResultScreen(
            isPunishmentActive: effectivePunishmentActive,
            punishmentType: effectivePunishmentType,
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF5D89CC),
      body: Consumer<HandSlapController>(
        builder: (context, controller, _) {
          _navigateToResultIfNeeded(controller);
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
                      child: RepaintBoundary(
                        child: IgnorePointer(
                          child: SvgPicture.asset(
                            'assets/svg/hs_water_bg.svg',
                            fit: BoxFit.contain,
                          ),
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
                          child: RepaintBoundary(
                            child: SvgPicture.asset(
                              'assets/svg/hs_spiderweb.svg',
                              fit: BoxFit.contain,
                            ),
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

    return Positioned.fill(
      key: const ValueKey('hs_fish_positioned'),
      child: Align(
        alignment: Alignment.topLeft,
        child: _GpuPositioned(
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
                child: RepaintBoundary(
                  child: SvgPicture.asset(
                    'assets/svg/hs_fish.svg',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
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

    return Positioned.fill(
      key: key,
      child: Align(
        alignment: Alignment.topLeft,
        child: _GpuPositioned(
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
              child: RepaintBoundary(child: pawArt),
            ),
          ),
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
      child: _HoldToExitButton(
        onExitConfirmed: () {
          controller.stopTimers();
          Navigator.of(context).pop();
        },
      ),
    );
  }
}

/// Tombol keluar bulat dengan ikon X (`Icons.close`) yang harus ditekan & ditahan
/// selama 1,5 detik hingga indikator loading melingkar penuh untuk keluar dari permainan.
class _HoldToExitButton extends StatefulWidget {
  const _HoldToExitButton({
    required this.onExitConfirmed,
  });

  final VoidCallback onExitConfirmed;

  @override
  State<_HoldToExitButton> createState() => _HoldToExitButtonState();
}

class _HoldToExitButtonState extends State<_HoldToExitButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _holdController;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _holdController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          widget.onExitConfirmed();
        }
      });
  }

  void _handleTapDown(TapDownDetails _) {
    AppAudioService.instance.playSfx(SfxType.tap);
    setState(() => _isPressed = true);
    _holdController.forward(from: 0.0);
  }

  void _cancelHold() {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
    if (_holdController.status != AnimationStatus.completed) {
      _holdController.stop();
      _holdController.value = 0.0;
    }
  }

  @override
  void dispose() {
    _holdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: HandSlapStrings.backToHome,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _handleTapDown,
        onTapUp: (_) => _cancelHold(),
        onTapCancel: _cancelHold,
        child: SizedBox(
          width: 48,
          height: 48,
          child: AnimatedBuilder(
            animation: _holdController,
            builder: (context, child) {
              final progress = _holdController.value;
              return Stack(
                alignment: Alignment.center,
                children: [
                  child!,
                  if (progress > 0.0)
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 3.5,
                        color: ClayColors.primary,
                        backgroundColor:
                            ClayColors.white.withValues(alpha: 0.2),
                      ),
                    ),
                ],
              );
            },
            child: ClaySurface(
              color: ClayColors.navy,
              shadowColor: const Color(0xFF0A0D18),
              radius: ClayRadius.pill,
              isCircle: true,
              pressed: _isPressed,
              width: 44,
              height: 44,
              child: const Center(
                child: Icon(
                  Icons.close,
                  color: ClayColors.white,
                  size: 20,
                ),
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
  late List<Widget> _cachedStarSlices;
  late double _cachedScale;

  static const double _clipSize = 26.0;

  List<Widget> _buildStarSlices(double scale) {
    return List<Widget>.generate(_stars.length, (i) {
      final spec = _stars[i];
      return RepaintBoundary(
        child: ClipRect(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: -(spec.center.dx - _clipSize / 2) * scale,
                top: -(spec.center.dy - _clipSize / 2) * scale,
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
      );
    }, growable: false);
  }

  @override
  void initState() {
    super.initState();
    _cachedScale = widget.scale;
    _cachedStarSlices = _buildStarSlices(widget.scale);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
  }

  @override
  void didUpdateWidget(covariant _BurstingStarsEffect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.scale - _cachedScale).abs() > 0.001) {
      _cachedScale = widget.scale;
      _cachedStarSlices = _buildStarSlices(widget.scale);
    }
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
    return RepaintBoundary(
      child: AnimatedBuilder(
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
          final baseLeft = (boxCenter.dx - _clipSize / 2) * scale;
          final baseTop = (boxCenter.dy - _clipSize / 2) * scale;
          final boxSize = _clipSize * scale;

          // Satu Opacity di luar Stack (1 saveLayer, bukan 8 saveLayer per frame)
          return Opacity(
            opacity: opacity,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (var i = 0; i < _stars.length; i++)
                  Positioned(
                    left: baseLeft,
                    top: baseTop,
                    width: boxSize,
                    height: boxSize,
                    child: Transform.translate(
                      offset: Offset.lerp(
                        (_stars[i].center - boxCenter) * 0.45 * scale,
                        (_stars[i].center - boxCenter) * 1.45 * scale,
                        moveProgress,
                      )!,
                      child: Transform.rotate(
                        angle: t * _stars[i].turns * 2 * math.pi,
                        child: Transform.scale(
                          scale: starScale,
                          child: _cachedStarSlices[i],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Pengganti `AnimatedPositioned` berbasis GPU `Transform.translate`
/// agar pergerakan cakar & ikan tidak memicu relayout `Stack` setiap frame.
class _GpuPositioned extends StatefulWidget {
  const _GpuPositioned({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.duration,
    required this.curve,
    required this.child,
  });

  final double left;
  final double top;
  final double width;
  final double height;
  final Duration duration;
  final Curve curve;
  final Widget child;

  @override
  State<_GpuPositioned> createState() => _GpuPositionedState();
}

class _GpuPositionedState extends State<_GpuPositioned>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Offset _from;
  late Offset _to;
  Curve _curve = Curves.linear;

  @override
  void initState() {
    super.initState();
    _from = Offset(widget.left, widget.top);
    _to = _from;
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration > Duration.zero
          ? widget.duration
          : const Duration(milliseconds: 1),
      value: 1.0,
    );
  }

  Offset _currentOffset() {
    final t = _curve.transform(_controller.value);
    return Offset.lerp(_from, _to, t)!;
  }

  @override
  void didUpdateWidget(covariant _GpuPositioned oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextTarget = Offset(widget.left, widget.top);
    if ((nextTarget - _to).distanceSquared > 0.01) {
      if (widget.duration <= Duration.zero) {
        _from = nextTarget;
        _to = nextTarget;
        _curve = Curves.linear;
        _controller.value = 1.0;
      } else {
        _from = _currentOffset();
        _to = nextTarget;
        _curve = widget.curve;
        _controller.duration = widget.duration;
        _controller.forward(from: 0.0);
      }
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
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: widget.child,
      ),
      builder: (context, child) {
        return Transform.translate(
          offset: _currentOffset(),
          child: child,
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
        label: HandSlapStrings.playerButtonSemantic(
          playerNum,
          score,
          targetScore,
        ),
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
