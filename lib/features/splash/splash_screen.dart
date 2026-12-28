import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/routes/app_routes.dart';
import '../../core/services/app_asset_preloader.dart';
import '../../core/services/app_audio_service.dart';
import '../../core/strings/app_strings.dart';
import '../../theme/clay_text.dart';
import '../../widgets/clay/clay_pressable.dart';
import 'widgets/splash_decorations.dart';

/// Full-screen Splash Screen matching the Just PlayIt! brand artwork.
///
/// Phase 1: Displays a smooth animated loading bar while [AppAssetPreloader]
/// pre-decodes all SVG vectors and initializes Rive animations so in-game
/// transitions run smoothly.
/// Phase 2: Reveals the tactile mint-teal `PLAY` button to enter [AppRoutes.home].
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.minLoadingDuration = const Duration(milliseconds: 1200),
  });

  final Duration minLoadingDuration;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _wheelController;
  late final AnimationController _floatController;

  late PreloadProgress _progress = PreloadProgress(
    progress: 0.0,
    label: AppStrings.splashPreparingAnimations,
  );
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _wheelController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _startPreload();
      }
    });
  }

  Future<void> _startPreload() async {
    await AppAssetPreloader.instance.preloadAll(
      minDuration: widget.minLoadingDuration,
      onProgress: (p) {
        if (!mounted) return;
        setState(() => _progress = p);
      },
    );
    if (!mounted) return;
    setState(() => _isReady = true);
  }

  void _onPlayPressed() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  void dispose() {
    _wheelController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _wheelController.stop();
      _floatController.stop();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          final wheelSize = math.min(w * 0.84, h * 0.42).clamp(220.0, 360.0);
          final wheelCenterY = h * 0.405;
          final dripWidth = wheelSize * 0.69;
          final dripHeight = wheelSize * 0.64;

          return Stack(
            clipBehavior: Clip.none,
            children: [
              // 1. Top-left floating blue die (5 pips)
              Positioned(
                top: h * 0.085,
                left: w * 0.21,
                child: _FloatingPiece(
                  controller: _floatController,
                  offsetY: 5,
                  phase: 0.0,
                  child: Transform.rotate(
                    angle: -0.58,
                    child: SizedBox(
                      width: wheelSize * 0.26,
                      height: wheelSize * 0.26,
                      child: const RepaintBoundary(
                        child: CustomPaint(
                          painter: SplashDicePainter(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 2. Top-right floating yellow pawn
              Positioned(
                top: h * 0.025,
                right: -w * 0.03,
                child: _FloatingPiece(
                  controller: _floatController,
                  offsetY: 6,
                  phase: 0.4,
                  child: Transform.rotate(
                    angle: -0.78,
                    child: SizedBox(
                      width: wheelSize * 0.36,
                      height: wheelSize * 0.44,
                      child: const RepaintBoundary(
                        child: CustomPaint(
                          painter: SplashPawnPainter(
                            color: Color(0xFFF8B84E),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 3. Mid-lower left green pawn
              Positioned(
                top: wheelCenterY + wheelSize * 0.43,
                left: -w * 0.07,
                child: _FloatingPiece(
                  controller: _floatController,
                  offsetY: 5,
                  phase: 0.7,
                  child: Transform.rotate(
                    angle: 0.58,
                    child: SizedBox(
                      width: wheelSize * 0.34,
                      height: wheelSize * 0.43,
                      child: const RepaintBoundary(
                        child: CustomPaint(
                          painter: SplashPawnPainter(
                            color: Color(0xFF2E9F68),
                            withShadow: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 4. Mid-lower right dark-blue playing card
              Positioned(
                top: wheelCenterY + wheelSize * 0.56,
                right: -w * 0.14,
                child: _FloatingPiece(
                  controller: _floatController,
                  offsetY: 6,
                  phase: 0.2,
                  child: Transform.rotate(
                    angle: -0.44,
                    child: SizedBox(
                      width: wheelSize * 0.45,
                      height: wheelSize * 0.62,
                      child: const RepaintBoundary(
                        child: CustomPaint(
                          painter: SplashCardPainter(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // 5. Bottom red-framed trapezoid game board
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: math.max(h * 0.135, 84.0),
                child: const CustomPaint(
                  painter: SplashBottomBoardPainter(),
                ),
              ),

              // 6. Yellow slime drips hanging directly underneath the wheel
              Positioned(
                left: (w - dripWidth) / 2,
                top: wheelCenterY + wheelSize * 0.26,
                width: dripWidth,
                height: dripHeight,
                child: const CustomPaint(
                  painter: SplashYellowDripsPainter(),
                ),
              ),

              // 7. Central rotating purple sunburst wheel + crisp vector logo
              Positioned(
                left: (w - wheelSize) / 2,
                top: wheelCenterY - wheelSize / 2,
                width: wheelSize,
                height: wheelSize,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedBuilder(
                      animation: _wheelController,
                      builder: (context, child) {
                        return Transform.rotate(
                          angle: _wheelController.value * 2 * math.pi,
                          child: child,
                        );
                      },
                      child: SizedBox(
                        width: wheelSize,
                        height: wheelSize,
                        child: const RepaintBoundary(
                          child: CustomPaint(
                            isComplex: true,
                            willChange: false,
                            painter: SplashSunburstWheelPainter(),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: wheelSize * 0.12,
                      ),
                      child: SvgPicture.asset(
                        'assets/svg/app_logo_wordmark.svg',
                        width: wheelSize * 0.78,
                        fit: BoxFit.contain,
                        semanticsLabel: 'Just PlayIt!',
                      ),
                    ),
                  ],
                ),
              ),

              // 8. Bottom-center action area: Loading Bar -> PLAY Button
              Positioned(
                left: 24,
                right: 24,
                bottom: math.max(h * 0.155, 100.0),
                child: Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 420),
                    switchInCurve: Curves.easeOutBack,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.86, end: 1.0)
                              .animate(animation),
                          child: child,
                        ),
                      );
                    },
                    child: _isReady
                        ? _SplashPlayButton(
                            key: const ValueKey('splash_play_btn'),
                            onTap: _onPlayPressed,
                          )
                        : _SplashLoadingIndicator(
                            key: const ValueKey('splash_loading_bar'),
                            progress: _progress,
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FloatingPiece extends StatelessWidget {
  const _FloatingPiece({
    required this.controller,
    required this.offsetY,
    required this.phase,
    required this.child,
  });

  final AnimationController controller;
  final double offsetY;
  final double phase;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, inner) {
        final wave = math.sin((controller.value + phase) * math.pi);
        return Transform.translate(
          offset: Offset(0, wave * offsetY),
          child: inner,
        );
      },
      child: child,
    );
  }
}

class _SplashLoadingIndicator extends StatelessWidget {
  const _SplashLoadingIndicator({
    super.key,
    required this.progress,
  });

  final PreloadProgress progress;

  @override
  Widget build(BuildContext context) {
    final pct = (progress.progress * 100).round();

    return SizedBox(
      width: 240,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 22,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F4F3),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF7CB5AA),
                width: 2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x24662483),
                  offset: Offset(0, 3),
                  blurRadius: 6,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: progress.progress),
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, _) {
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: (constraints.maxWidth * value)
                              .clamp(12.0, constraints.maxWidth),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF78C7B8),
                                Color(0xFF2FA36B),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  progress.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ClayText.caption.copyWith(
                    color: const Color(0xFF4A5568),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '$pct%',
                style: ClayText.caption.copyWith(
                  color: const Color(0xFF662483),
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SplashPlayButton extends StatelessWidget {
  const _SplashPlayButton({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ClayPressable(
      onTap: onTap,
      semanticLabel: 'PLAY',
      tapSfx: SfxType.gameStart,
      builder: (context, pressed) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          width: 226,
          height: 64,
          transform: Matrix4.translationValues(0, pressed ? 3 : 0, 0),
          decoration: BoxDecoration(
            color: const Color(0xFFA2DDD1),
            borderRadius: BorderRadius.circular(16),
            boxShadow: pressed
                ? const [
                    BoxShadow(
                      color: Color(0xFF78B5A9),
                      offset: Offset(0, 2),
                      blurRadius: 0,
                    ),
                  ]
                : const [
                    BoxShadow(
                      color: Color(0xFF78B5A9),
                      offset: Offset(0, 5),
                      blurRadius: 0,
                    ),
                    BoxShadow(
                      color: Color(0x1E000000),
                      offset: Offset(0, 8),
                      blurRadius: 12,
                    ),
                  ],
          ),
          child: Center(
            child: Text(
              'PLAY',
              style: ClayText.headline.copyWith(
                color: const Color(0xFF1F2426),
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.6,
                height: 1.0,
              ),
            ),
          ),
        );
      },
    );
  }
}
