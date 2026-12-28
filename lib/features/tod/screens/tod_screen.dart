import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/app_audio_service.dart';
import '../../../core/strings/tod_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../models/tod_card.dart';
import '../providers/tod_bank_controller.dart';
import '../widgets/tod_flip_card.dart';

class TodScreen extends StatefulWidget {
  const TodScreen({super.key});

  @override
  State<TodScreen> createState() => _TodScreenState();
}

class _TodScreenState extends State<TodScreen>
    with TickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  late final AnimationController _spinController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  final math.Random _random = math.Random();
  final ValueNotifier<double> _pointerAngleNotifier = ValueNotifier<double>(
    0.0,
  );
  double _startSpinAngle = 0.0;
  double _targetSpinAngle = 0.0;
  int _lastSpinHalfTurn = 0;
  bool _isSpinning = false;

  TodType? _selectedType;
  TodPrompt? _activePrompt;

  @override
  void initState() {
    super.initState();
    _spinController.addListener(() {
      final t = Curves.easeOutCubic.transform(_spinController.value);
      final nextAngle = _startSpinAngle + (_targetSpinAngle - _startSpinAngle) * t;
      final halfTurn = (nextAngle / math.pi).floor();
      if (_isSpinning && halfTurn != _lastSpinHalfTurn) {
        _lastSpinHalfTurn = halfTurn;
        AppAudioService.instance.playSfx(SfxType.tick);
      }
      _pointerAngleNotifier.value = nextAngle;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _spinController.dispose();
    _pointerAngleNotifier.dispose();
    super.dispose();
  }

  void _onSpinRandom() {
    if (_isSpinning || _controller.isAnimating || _selectedType != null) return;

    final pickedType = _random.nextBool() ? TodType.truth : TodType.dare;
    // Truth points upward (0 rad), Dare points downward (pi rad)
    final finalTarget = pickedType == TodType.truth ? 0.0 : math.pi;
    final fullSpins = 4 * 2 * math.pi;

    final currentAngle = _pointerAngleNotifier.value;
    final currentMod = currentAngle % (2 * math.pi);
    final additionalRot = (finalTarget - currentMod) + fullSpins;

    AppAudioService.instance.playSfx(SfxType.whoosh);
    setState(() {
      _isSpinning = true;
      _startSpinAngle = currentAngle;
      _targetSpinAngle = currentAngle + additionalRot;
      _lastSpinHalfTurn = (currentAngle / math.pi).floor();
    });

    if (MediaQuery.disableAnimationsOf(context)) {
      _spinController.value = 1.0;
      _pointerAngleNotifier.value = _targetSpinAngle;
      _isSpinning = false;
      _onSelectMode(pickedType);
    } else {
      _spinController.forward(from: 0.0).then((_) {
        if (!mounted) return;
        setState(() => _isSpinning = false);
        _onSelectMode(pickedType);
      });
    }
  }

  void _onSelectMode(TodType type) {
    if (_controller.isAnimating || _selectedType != null) return;
    final prompt = context.read<TodBankController>().drawPrompt(type);
    AppAudioService.instance.playSfx(SfxType.gameStart);
    setState(() {
      _selectedType = type;
      _activePrompt = prompt;
    });

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward(from: 0.0);
    }
  }

  void _onBackToHome() {
    if (_controller.isAnimating) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0.0;
      setState(() {
        _selectedType = null;
        _activePrompt = null;
      });
    } else {
      _controller.reverse().then((_) {
        if (!mounted) return;
        setState(() {
          _selectedType = null;
          _activePrompt = null;
        });
      });
    }
  }

  void _showDifficultySheet(BuildContext context) {
    final controller = context.read<TodBankController>();
    final current = controller.selectedDifficulty;
    final c = context.clay;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(ClaySpace.s16),
            child: ClaySurface(
              color: c.surface,
              radius: ClayRadius.lg,
              padding: const EdgeInsets.all(ClaySpace.s20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const ClaySphere(
                        diameter: 36,
                        color: ClayColors.violetDeep,
                        icon: Icons.tune_rounded,
                        iconSize: 18,
                      ),
                      const SizedBox(width: ClaySpace.s12),
                      Expanded(
                        child: Text(
                          TodStrings.difficultyMenuTitle,
                          style: ClayText.cardTitleSm.copyWith(color: c.ink),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded, color: c.secondaryText),
                        onPressed: () {
                          AppAudioService.instance.playSfx(SfxType.tap);
                          Navigator.of(sheetContext).pop();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: ClaySpace.s16),
                  _DifficultyOptionTile(
                    title: TodStrings.allDifficulties,
                    subtitle: TodStrings.allDifficultiesSubtitle,
                    isSelected: current == null,
                    onTap: () {
                      controller.setSelectedDifficulty(null);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                  const SizedBox(height: ClaySpace.s10),
                  _DifficultyOptionTile(
                    title:
                        '${TodStrings.packEasyTitle} (${TodStrings.difficultyEasy})',
                    subtitle: TodStrings.packEasySubtitle,
                    isSelected: current == TodDifficulty.easy,
                    onTap: () {
                      controller.setSelectedDifficulty(TodDifficulty.easy);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                  const SizedBox(height: ClaySpace.s10),
                  _DifficultyOptionTile(
                    title:
                        '${TodStrings.packMediumTitle} (${TodStrings.difficultyMedium})',
                    subtitle: TodStrings.packMediumSubtitle,
                    isSelected: current == TodDifficulty.medium,
                    onTap: () {
                      controller.setSelectedDifficulty(TodDifficulty.medium);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                  const SizedBox(height: ClaySpace.s10),
                  _DifficultyOptionTile(
                    title:
                        '${TodStrings.packHardTitle} (${TodStrings.difficultyHard})',
                    subtitle: TodStrings.packHardSubtitle,
                    isSelected: current == TodDifficulty.hard,
                    onTap: () {
                      controller.setSelectedDifficulty(TodDifficulty.hard);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ClayColors.dareDark,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = Size(constraints.maxWidth, constraints.maxHeight);
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = Curves.easeInOut.transform(_controller.value);

              return Stack(
                fit: StackFit.expand,
                children: [
                  // 1. Diagonal split background
                  RepaintBoundary(
                    child: CustomPaint(
                      size: size,
                      painter: _SplitBackgroundPainter(
                        progress: t,
                        selectedType: _selectedType,
                      ),
                    ),
                  ),

                  // 2. Interactive tap areas on Home
                  if (t < 0.95)
                    _HomeTouchOverlay(
                      size: size,
                      onSelectMode: _onSelectMode,
                    ),

                  // 3. Morphing labels (Group 19 Truth & Group 20 Dare)
                  IgnorePointer(
                    child: _buildLabels(size, t),
                  ),

                  // 4. Center random spin button with pointer (tanpa rebuild ClaySurface per frame)
                  if (t < 0.95)
                    Center(
                      child: Opacity(
                        opacity: (1.0 - t * 2.0).clamp(0.0, 1.0),
                        child: _CenterSpinWheel(
                          angleListenable: _pointerAngleNotifier,
                          isSpinning: _isSpinning,
                          onTap: _onSpinRandom,
                        ),
                      ),
                    ),

                  // 5. Mode Screen content (Card + Button)
                  if (t > 0.05 && _activePrompt != null && _selectedType != null)
                    _buildModeContent(size, t),

                  // 5. Top Bar: Back Button, Difficulty Menu, Bank Kartu Action
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 8,
                    left: 12,
                    right: 12,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Back Button
                        Semantics(
                          button: true,
                          label: TodStrings.backButtonSemanticLabel,
                          child: IconButton(
                            icon: Icon(
                              Icons.arrow_back_rounded,
                              color: ClayColors.white.withValues(alpha: 0.85),
                              size: 24,
                            ),
                            onPressed: () {
                              AppAudioService.instance.playSfx(SfxType.tap);
                              if (_controller.value > 0) {
                                _onBackToHome();
                              } else {
                                Navigator.of(context).pop();
                              }
                            },
                          ),
                        ),
                        // Difficulty Menu Pill
                        if (t < 0.95)
                          Opacity(
                            opacity: (1.0 - t * 1.5).clamp(0.0, 1.0),
                            child: _DifficultySelectorPill(
                              onTap: () => _showDifficultySheet(context),
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                        // Bank Kartu Action
                        Semantics(
                          button: true,
                          label: TodStrings.cardBankTooltip,
                          child: IconButton(
                            icon: Icon(
                              Icons.style_rounded,
                              color: ClayColors.white.withValues(alpha: 0.85),
                              size: 24,
                            ),
                            onPressed: () {
                              AppAudioService.instance.playSfx(SfxType.tap);
                              Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.todBank);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildLabels(Size size, double t) {
    final w = size.width;
    final h = size.height;
    final isTruth = _selectedType == TodType.truth;
    final isDare = _selectedType == TodType.dare;

    // Truth label (Group 19): 138x46 ratio = 3.0
    // Home: width 230, height 76.67, y = 150 (on 844h)
    // Header: width 166, height 55.33, y = 60
    final truthHomeW = math.min(230.0, w * 0.59);
    final truthHomeX = (w - truthHomeW) / 2;
    final truthHomeY = math.max(60.0, h * 0.177);

    final truthHeaderW = math.min(166.0, w * 0.43);
    final truthHeaderX = (w - truthHeaderW) / 2;
    const truthHeaderY = 60.0;

    final currentTruthW = isTruth
        ? _lerp(truthHomeW, truthHeaderW, t)
        : truthHomeW;
    final currentTruthH = currentTruthW / 3.0;
    final currentTruthX = isTruth
        ? _lerp(truthHomeX, truthHeaderX, t)
        : truthHomeX;
    final currentTruthY = isTruth
        ? _lerp(truthHomeY, truthHeaderY, t)
        : truthHomeY;
    final truthOpacity = isDare ? (1.0 - t * 2.0).clamp(0.0, 1.0) : 1.0;

    // Dare label (Group 20): 105x52 ratio = 2.019
    // Home: width 210, height 104, y = 620 (on 844h)
    // Header: width 140, height 69.33, y = 60
    final dareHomeW = math.min(210.0, w * 0.54);
    final dareHomeH = dareHomeW / 2.019;
    final dareHomeX = (w - dareHomeW) / 2;
    final dareHomeY = math.min(h - dareHomeH - 80, h * 0.73);

    final dareHeaderW = math.min(140.0, w * 0.36);
    final dareHeaderX = (w - dareHeaderW) / 2;
    const dareHeaderY = 60.0;

    final currentDareW = isDare
        ? _lerp(dareHomeW, dareHeaderW, t)
        : dareHomeW;
    final currentDareH = currentDareW / 2.019;
    final dareHomeActualX = isDare
        ? _lerp(dareHomeX, dareHeaderX, t)
        : dareHomeX;
    final currentDareY = isDare
        ? _lerp(dareHomeY, dareHeaderY, t)
        : dareHomeY;
    final dareOpacity = isTruth ? (1.0 - t * 2.0).clamp(0.0, 1.0) : 1.0;

    return Stack(
      children: [
        // Truth label
        if (truthOpacity > 0)
          Positioned(
            left: currentTruthX,
            top: currentTruthY,
            width: currentTruthW,
            height: currentTruthH,
            child: Opacity(
              opacity: truthOpacity,
              child: RepaintBoundary(
                child: SvgPicture.asset(
                  TodStrings.svgLabelTruth,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

        // Dare label
        if (dareOpacity > 0)
          Positioned(
            left: dareHomeActualX,
            top: currentDareY,
            width: currentDareW,
            height: currentDareH,
            child: Opacity(
              opacity: dareOpacity,
              child: RepaintBoundary(
                child: SvgPicture.asset(
                  TodStrings.svgLabelDare,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildModeContent(Size size, double t) {
    // Fade & slide in with Interval
    final contentT = (t - 0.3) / 0.7;
    final contentProgress = contentT.clamp(0.0, 1.0);
    final opacity = Curves.easeOut.transform(contentProgress);
    final slideY = (1.0 - Curves.easeOutCubic.transform(contentProgress)) * 40;

    final isTruth = _selectedType == TodType.truth;
    final buttonFill = isTruth ? ClayColors.truthLight : ClayColors.dareLight;
    final buttonTextColor = isTruth ? ClayColors.truthDark : ClayColors.dareDark;

    final cardWidth = math.min(270.0, size.width * 0.65);

    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(0, slideY),
        child: SafeArea(
          child: Column(
            children: [
              // Space below header label (header at y=60, height ~60)
              const SizedBox(height: 100),
              // Centered Card
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: cardWidth,
                    child: AspectRatio(
                      aspectRatio: 243 / 340,
                      child: TodFlipCard(
                        key: ValueKey(_activePrompt),
                        prompt: _activePrompt!,
                      ),
                    ),
                  ),
                ),
              ),
              // Bottom "Pilih kembali kartu" Button
              Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: Center(
                  child: SizedBox(
                    width: math.min(300.0, size.width - 48),
                    height: 56,
                    child: Material(
                      color: buttonFill,
                      borderRadius: BorderRadius.circular(28),
                      child: InkWell(
                        onTap: _onBackToHome,
                        borderRadius: BorderRadius.circular(28),
                        child: Center(
                          child: Text(
                            TodStrings.pickAgainButton,
                            style: ClayText.todButton.copyWith(
                              color: buttonTextColor,
                            ),
                          ),
                        ),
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

  double _lerp(double a, double b, double t) => a + (b - a) * t;
}

/// CustomPainter for the diagonal split background and animated transition.
class _SplitBackgroundPainter extends CustomPainter {
  const _SplitBackgroundPainter({
    required this.progress,
    required this.selectedType,
  });

  final double progress;
  final TodType? selectedType;

  static const double angleRad = 12 * math.pi / 180;
  static const double stripThickness = 18.0;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    // Tan of 12 degrees
    final tanA = math.tan(angleRad);
    final cosA = math.cos(angleRad);
    // Vertical strip thickness: 18 / cos(12°)
    final stripV = stripThickness / cosA;

    // Calculate animated center y
    double currentCy = cy;
    final extra = w * tanA + 160;

    if (selectedType == TodType.truth) {
      // Moves DOWN off screen
      currentCy = cy + (h / 2 + extra) * progress;
    } else if (selectedType == TodType.dare) {
      // Moves UP off screen
      currentCy = cy - (h / 2 + extra) * progress;
    }

    // Line function: y = currentCy - tanA * (x - cx)
    double lineY(double x) => currentCy - tanA * (x - cx);

    final yLeft = lineY(0);
    final yRight = lineY(w);

    final truthDarkPaint = Paint()
      ..color = ClayColors.truthDark
      ..isAntiAlias = true;
    final dareDarkPaint = Paint()
      ..color = ClayColors.dareDark
      ..isAntiAlias = true;
    final truthLightPaint = Paint()
      ..color = ClayColors.truthLight
      ..isAntiAlias = true;
    final dareLightPaint = Paint()
      ..color = ClayColors.dareLight
      ..isAntiAlias = true;

    // 1. Truth background polygon (top area)
    final truthPath = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, yRight - stripV)
      ..lineTo(0, yLeft - stripV)
      ..close();
    canvas.drawPath(truthPath, truthDarkPaint);

    // 2. Truth light strip (above center line)
    final truthStripPath = Path()
      ..moveTo(0, yLeft - stripV)
      ..lineTo(w, yRight - stripV)
      ..lineTo(w, yRight)
      ..lineTo(0, yLeft)
      ..close();
    canvas.drawPath(truthStripPath, truthLightPaint);

    // 3. Dare light strip (below center line)
    final dareStripPath = Path()
      ..moveTo(0, yLeft)
      ..lineTo(w, yRight)
      ..lineTo(w, yRight + stripV)
      ..lineTo(0, yLeft + stripV)
      ..close();
    canvas.drawPath(dareStripPath, dareLightPaint);

    // 4. Dare background polygon (bottom area)
    final darePath = Path()
      ..moveTo(0, yLeft + stripV)
      ..lineTo(w, yRight + stripV)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(darePath, dareDarkPaint);
  }

  @override
  bool shouldRepaint(covariant _SplitBackgroundPainter old) =>
      old.progress != progress || old.selectedType != selectedType;
}

/// Touch area detection for the diagonal split screen on Home.
class _HomeTouchOverlay extends StatelessWidget {
  const _HomeTouchOverlay({
    required this.size,
    required this.onSelectMode,
  });

  final Size size;
  final ValueChanged<TodType> onSelectMode;

  static const double angleRad = 12 * math.pi / 180;

  @override
  Widget build(BuildContext context) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final tanA = math.tan(angleRad);

    return Stack(
      children: [
        // Truth top region
        Positioned(
          left: 0,
          top: 0,
          width: size.width,
          height: cy,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelectMode(TodType.truth),
            child: Semantics(
              button: true,
              label: TodStrings.pickTruthSemanticLabel,
              child: const SizedBox.expand(),
            ),
          ),
        ),
        // Dare bottom region
        Positioned(
          left: 0,
          top: cy,
          width: size.width,
          height: size.height - cy,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelectMode(TodType.dare),
            child: Semantics(
              button: true,
              label: TodStrings.pickDareSemanticLabel,
              child: const SizedBox.expand(),
            ),
          ),
        ),
        // Exact diagonal split boundary overlay
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTapUp: (details) {
              final pos = details.localPosition;
              final lineY = cy - tanA * (pos.dx - cx);
              if (pos.dy < lineY) {
                onSelectMode(TodType.truth);
              } else {
                onSelectMode(TodType.dare);
              }
            },
          ),
        ),
      ],
    );
  }
}


class _DifficultySelectorPill extends StatelessWidget {
  const _DifficultySelectorPill({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TodBankController>();
    final selected = controller.selectedDifficulty;
    final label = selected != null
        ? '${selected.packTitle} (${selected.label})'
        : TodStrings.allDifficulties;

    return ClayPressable(
      onTap: onTap,
      semanticLabel: TodStrings.selectDifficultySemanticLabel,
      builder: (context, pressed) => ExcludeSemantics(
        child: ClaySurface(
          color: ClayColors.white.withValues(alpha: 0.20),
          radius: ClayRadius.pill,
          pressed: pressed,
          padding: const EdgeInsets.symmetric(
            horizontal: ClaySpace.s12,
            vertical: ClaySpace.s8,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.tune_rounded,
                size: 16,
                color: ClayColors.white,
              ),
              const SizedBox(width: ClaySpace.s6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ClayText.caption.copyWith(
                    color: ClayColors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: ClaySpace.s4),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 18,
                color: ClayColors.white,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DifficultyOptionTile extends StatelessWidget {
  const _DifficultyOptionTile({
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClayPressable(
      onTap: onTap,
      builder: (context, pressed) => ClaySurface(
        color: isSelected ? ClayColors.violetLight : c.well,
        shadowColor: isSelected ? ClayColors.violetDeep : null,
        radius: ClayRadius.md,
        pressed: pressed,
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpace.s14,
          vertical: ClaySpace.s12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: ClayText.cardTitleSm.copyWith(
                      color: isSelected ? ClayColors.violetDeep : c.ink,
                    ),
                  ),
                  const SizedBox(height: ClaySpace.s4),
                  Text(
                    subtitle,
                    style: ClayText.caption.copyWith(color: c.secondaryText),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: ClayColors.violetDeep,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

/// Center spin button with a rotating pointer needle pointing to Truth or Dare.
class _CenterSpinWheel extends StatelessWidget {
  const _CenterSpinWheel({
    required this.angleListenable,
    required this.isSpinning,
    required this.onTap,
  });

  final ValueNotifier<double> angleListenable;
  final bool isSpinning;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const cachedPointer = RepaintBoundary(
      child: CustomPaint(
        size: Size(140, 140),
        isComplex: true,
        willChange: false,
        painter: _SpinPointerPainter(),
      ),
    );

    return SizedBox(
      width: 140,
      height: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Rotating needle pointer (hanya Transform.rotate yang update 60fps; ClaySurface diam)
          ValueListenableBuilder<double>(
            valueListenable: angleListenable,
            child: cachedPointer,
            builder: (context, angle, child) {
              return Transform.rotate(
                angle: angle,
                child: child,
              );
            },
          ),
          // Center interactive clay button
          ClayPressable(
            onTap: () {
              if (!isSpinning) {
                onTap();
              }
            },
            semanticLabel: TodStrings.spinRandomSemanticLabel,
            builder: (context, pressed) => ClaySurface(
              color: ClayColors.white,
              shadowColor: ClayColors.navy.withValues(alpha: 0.45),
              radius: ClayRadius.pill,
              pressed: pressed || isSpinning,
              padding: const EdgeInsets.all(ClaySpace.s12),
              child: SizedBox(
                width: 60,
                height: 60,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.casino_rounded,
                      size: 26,
                      color: isSpinning
                          ? ClayColors.primary
                          : ClayColors.navy,
                    ),
                    const SizedBox(height: 2),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        TodStrings.spinRandomButtonText,
                        maxLines: 1,
                        style: ClayText.caption.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: isSpinning
                              ? ClayColors.primary
                              : ClayColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpinPointerPainter extends CustomPainter {
  const _SpinPointerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Arrow pointing towards top (Truth side) when angle is 0
    final arrowPath = Path()
      ..moveTo(cx, 4) // Arrow tip
      ..lineTo(cx - 13, 34)
      ..lineTo(cx - 5, 30)
      ..lineTo(cx - 5, cy - 20)
      ..lineTo(cx + 5, cy - 20)
      ..lineTo(cx + 5, 30)
      ..lineTo(cx + 13, 34)
      ..close();

    // Soft drop shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.28)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.save();
    canvas.translate(0, 3);
    canvas.drawPath(arrowPath, shadowPaint);
    canvas.restore();

    // Base pointer body (Golden Amber Clay)
    final arrowPaint = Paint()
      ..color = ClayColors.primary
      ..isAntiAlias = true;
    canvas.drawPath(arrowPath, arrowPaint);

    // Tip highlight highlight
    final tipPath = Path()
      ..moveTo(cx, 4)
      ..lineTo(cx - 13, 34)
      ..lineTo(cx, 26)
      ..close();
    final tipHighlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..isAntiAlias = true;
    canvas.drawPath(tipPath, tipHighlightPaint);

    // Subtle rim border
    final strokePaint = Paint()
      ..color = ClayColors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..isAntiAlias = true;
    canvas.drawPath(arrowPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
