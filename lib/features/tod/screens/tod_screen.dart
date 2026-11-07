import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/tod_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../models/tod_card.dart';
import '../providers/tod_bank_controller.dart';
import '../widgets/tod_flip_card.dart';

class TodScreen extends StatefulWidget {
  const TodScreen({super.key});

  @override
  State<TodScreen> createState() => _TodScreenState();
}

class _TodScreenState extends State<TodScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  TodType? _selectedType;
  TodPrompt? _activePrompt;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSelectMode(TodType type) {
    if (_controller.isAnimating || _selectedType != null) return;
    final prompt = context.read<TodBankController>().drawPrompt(type);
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
              final t = CurvedAnimation(
                parent: _controller,
                curve: Curves.easeInOut,
              ).value;

              return Stack(
                fit: StackFit.expand,
                children: [
                  // 1. Diagonal split background
                  CustomPaint(
                    size: size,
                    painter: _SplitBackgroundPainter(
                      progress: t,
                      selectedType: _selectedType,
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

                  // 4. Mode Screen content (Card + Button)
                  if (t > 0.05 && _activePrompt != null && _selectedType != null)
                    _buildModeContent(size, t),

                  // 5. Subtle Bank Kartu action in safe top-right
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 10,
                    right: 16,
                    child: Semantics(
                      button: true,
                      label: TodStrings.cardBankTooltip,
                      child: IconButton(
                        icon: Icon(
                          Icons.style_rounded,
                          color: ClayColors.white.withValues(alpha: 0.85),
                          size: 24,
                        ),
                        onPressed: () =>
                            Navigator.of(context).pushNamed(AppRoutes.todBank),
                      ),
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
              child: SvgPicture.asset(
                TodStrings.svgLabelTruth,
                fit: BoxFit.contain,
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
              child: SvgPicture.asset(
                TodStrings.svgLabelDare,
                fit: BoxFit.contain,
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