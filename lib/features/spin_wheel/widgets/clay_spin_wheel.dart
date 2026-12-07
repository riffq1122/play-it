import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/strings/spin_wheel_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../models/spin_wheel_models.dart';

/// Roda putar berbentuk setengah-lingkaran besar terpotong di tepi bawah,
/// lengkap dengan penunjuk tetes air di puncak (jam 12) dan tombol hub tengah
/// bergaya Matte Clay PLAYiT.
///
/// Dioptimalkan agar kanvas juring & teks hanya digambar sekali ke tekstur GPU
/// (`RepaintBoundary`) lalu diputar menggunakan `Transform.rotate` tanpa
/// me-layout `TextPainter` atau blur ulang setiap frame.
class ClaySpinWheel extends StatelessWidget {
  const ClaySpinWheel({
    super.key,
    required this.items,
    this.angle = 0.0,
    this.angleListenable,
    required this.isSpinning,
    required this.canSpin,
    required this.onSpinTap,
    this.pointerWobble = 0.0,
    this.pointerWobbleListenable,
  });

  final List<SpinWheelItem> items;
  final double angle;
  final ValueListenable<double>? angleListenable;
  final bool isSpinning;
  final bool canSpin;
  final VoidCallback onSpinTap;
  final double pointerWobble;
  final ValueListenable<double>? pointerWobbleListenable;

  static const _slicePalettes = <({Color light, Color mid})>[
    (light: ClayColors.lavenderLight, mid: ClayColors.lavenderMid),
    (light: ClayColors.coralLight, mid: ClayColors.coralMid),
    (light: ClayColors.amberLight, mid: ClayColors.amberMid),
    (light: ClayColors.skyLight, mid: ClayColors.skyMid),
    (light: ClayColors.mintLight, mid: ClayColors.mintMid),
    (light: ClayColors.violetLight, mid: ClayColors.violetMid),
  ];

  /// Mengembalikan warna segmen ke-[index] dari [total] segmen tanpa dua
  /// segmen bertetangga memakai warna yang sama.
  static ({Color light, Color mid}) paletteForSlice(int index, int total) {
    final len = _slicePalettes.length;
    if (total > 1 && index == total - 1 && index % len == 0) {
      return _slicePalettes[2];
    }
    return _slicePalettes[index % len];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availW = constraints.maxWidth;
        final availH = constraints.maxHeight;

        const outerRimThickness = 12.0;
        const pointerOverhang = 30.0;

        // Tentukan jari-jari roda besar agar ~60% roda terlihat dan hub tengah
        // selalu nyaman ditekan di atas tepi bawah layar.
        final tentativeRadius = (availW * 0.62).clamp(120.0, 265.0);
        final hubRadius = (tentativeRadius * 0.19).clamp(32.0, 44.0);
        final bottomClearance = hubRadius + 18.0;
        final maxVerticalRadius = math.max(
          96.0,
          availH - bottomClearance - pointerOverhang - outerRimThickness,
        );
        final radius = math.min(tentativeRadius, maxVerticalRadius);
        final effectiveHubRadius = (radius * 0.20).clamp(30.0, 44.0);

        final cx = availW / 2;
        final cy = availH - (effectiveHubRadius + 18.0);
        final pointerTopY = cy - radius - outerRimThickness - 22.0;
        final discDiameter = radius * 2;

        // Cakram roda statis yang di-cache satu kali ke GPU texture.
        final cachedDisc = RepaintBoundary(
          child: CustomPaint(
            size: Size(discDiameter, discDiameter),
            isComplex: true,
            willChange: false,
            painter: _SpinWheelDiscPainter(
              items: items,
              radius: radius,
              hubRadius: effectiveHubRadius,
              inkColor: c.ink,
              wellColor: c.well,
            ),
          ),
        );

        final cachedPointer = RepaintBoundary(
          child: CustomPaint(
            isComplex: true,
            willChange: false,
            painter: _TeardropPointerPainter(
              fillColor: ClayColors.lavenderDeep,
              innerDotColor: ClayColors.white,
              shadowColor: c.shadow,
            ),
          ),
        );

        return ClipRect(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // 1a. Bayangan & bingkai cincin luar statis (tidak digambar ulang saat berputar)
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: Size(availW, availH),
                      isComplex: true,
                      willChange: false,
                      painter: _SpinWheelBackdropPainter(
                        center: Offset(cx, cy),
                        radius: radius,
                        outerRimThickness: outerRimThickness,
                        wellColor: c.well,
                      ),
                    ),
                  ),
                ),
              ),

              // 1b. Cakram juring + teks berputar murni lewat GPU Transform.rotate (bilinear halus)
              Positioned(
                left: cx - radius,
                top: cy - radius,
                width: discDiameter,
                height: discDiameter,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: canSpin && !isSpinning ? onSpinTap : null,
                  child: angleListenable != null
                      ? ValueListenableBuilder<double>(
                          valueListenable: angleListenable!,
                          child: cachedDisc,
                          builder: (context, currentAngle, child) {
                            return Transform.rotate(
                              angle: currentAngle,
                              filterQuality: FilterQuality.low,
                              child: child,
                            );
                          },
                        )
                      : Transform.rotate(
                          angle: angle,
                          filterQuality: FilterQuality.low,
                          child: cachedDisc,
                        ),
                ),
              ),

              // 2. Tombol hub tengah melingkar (ClayPressable)
              Positioned(
                left: cx - effectiveHubRadius,
                top: cy - effectiveHubRadius,
                width: effectiveHubRadius * 2,
                height: effectiveHubRadius * 2,
                child: ClayPressable(
                  onTap: canSpin && !isSpinning ? onSpinTap : () {},
                  tapSfx: null,
                  semanticLabel: SpinWheelStrings.spinHubSemanticLabel,
                  builder: (context, pressed) {
                    return ClaySurface(
                      color: ClayColors.white,
                      shadowColor: ClayColors.lavenderDeep,
                      isCircle: true,
                      pressed: pressed,
                      width: effectiveHubRadius * 2,
                      height: effectiveHubRadius * 2,
                      child: Center(
                        child: ExcludeSemantics(
                          child: Icon(
                            isSpinning
                                ? Icons.sync_rounded
                                : Icons.donut_large_rounded,
                            size: (effectiveHubRadius * 0.85).clamp(24.0, 34.0),
                            color: canSpin
                                ? ClayColors.lavenderDeep
                                : c.secondaryText.withValues(alpha: 0.45),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // 3. Penunjuk bentuk tetes air di puncak roda (jam 12)
              Positioned(
                left: cx - 26,
                top: pointerTopY,
                width: 52,
                height: 68,
                child: IgnorePointer(
                  child: pointerWobbleListenable != null
                      ? ValueListenableBuilder<double>(
                          valueListenable: pointerWobbleListenable!,
                          child: cachedPointer,
                          builder: (context, wobble, child) {
                            return Transform.rotate(
                              angle: wobble,
                              alignment: const Alignment(0, -0.35),
                              filterQuality: FilterQuality.low,
                              child: child,
                            );
                          },
                        )
                      : Transform.rotate(
                          angle: pointerWobble,
                          alignment: const Alignment(0, -0.35),
                          filterQuality: FilterQuality.low,
                          child: cachedPointer,
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Painter statis untuk bayangan lembut dan bingkai cincin luar roda.
class _SpinWheelBackdropPainter extends CustomPainter {
  const _SpinWheelBackdropPainter({
    required this.center,
    required this.radius,
    required this.outerRimThickness,
    required this.wellColor,
  });

  final Offset center;
  final double radius;
  final double outerRimThickness;
  final Color wellColor;

  @override
  void paint(Canvas canvas, Size size) {
    final outerRadius = radius + outerRimThickness;

    final wheelShadowPaint = Paint()
      ..color = Color.lerp(ClayColors.lavenderDeep, ClayColors.navy, 0.45)!
          .withValues(alpha: 0.20)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);
    canvas.drawCircle(center.translate(0, 6), outerRadius, wheelShadowPaint);

    final rimPaint = Paint()
      ..color = Color.lerp(ClayColors.lavenderMid, wellColor, 0.35)!
      ..isAntiAlias = true;
    canvas.drawCircle(center, outerRadius, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _SpinWheelBackdropPainter old) {
    return old.center != center ||
        old.radius != radius ||
        old.outerRimThickness != outerRimThickness ||
        old.wellColor != wellColor;
  }
}

/// Painter cakram roda pada sudut `0.0` (di-cache sekali oleh `RepaintBoundary`).
class _SpinWheelDiscPainter extends CustomPainter {
  const _SpinWheelDiscPainter({
    required this.items,
    required this.radius,
    required this.hubRadius,
    required this.inkColor,
    required this.wellColor,
  });

  final List<SpinWheelItem> items;
  final double radius;
  final double hubRadius;
  final Color inkColor;
  final Color wellColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final wheelRect = Rect.fromCircle(center: center, radius: radius);

    if (items.isEmpty) {
      final emptyPaint = Paint()
        ..color = wellColor
        ..isAntiAlias = true;
      canvas.drawCircle(center, radius, emptyPaint);
      return;
    }

    final count = items.length;
    const twoPi = 2 * math.pi;
    final sweep = twoPi / count;
    final baseStart = -math.pi / 2 - sweep / 2;

    for (var i = 0; i < count; i++) {
      final startAngle = baseStart + i * sweep;
      final palette = ClaySpinWheel.paletteForSlice(i, count);

      final slicePaint = Paint()
        ..shader = RadialGradient(
          colors: [palette.light, palette.mid],
          stops: const [0.45, 1.0],
        ).createShader(wheelRect)
        ..isAntiAlias = true;

      canvas.drawArc(wheelRect, startAngle, sweep, true, slicePaint);
    }

    final innerRimStroke = Paint()
      ..color = ClayColors.navy.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..isAntiAlias = true;
    canvas.drawCircle(center, radius - 1.0, innerRimStroke);

    final textStart = hubRadius + 16.0;
    final textEnd = radius - 16.0;
    final maxTextWidth = math.max(36.0, textEnd - textStart);
    final fontSize = count >= 10 ? 12.0 : (count >= 7 ? 13.0 : 14.0);
    final textStyle = ClayText.cardTitleSm.copyWith(
      fontSize: fontSize,
      color: inkColor,
      letterSpacing: 0.3,
    );

    for (var i = 0; i < count; i++) {
      final midAngle = baseStart + (i + 0.5) * sweep;
      final textPainter = TextPainter(
        text: TextSpan(text: items[i].text, style: textStyle),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '...',
        textAlign: TextAlign.center,
      )..layout(maxWidth: maxTextWidth);

      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(midAngle);

      final centeredX = textStart + (maxTextWidth - textPainter.width) / 2;
      textPainter.paint(canvas, Offset(centeredX, -textPainter.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SpinWheelDiscPainter old) {
    return old.items != items ||
        old.radius != radius ||
        old.hubRadius != hubRadius ||
        old.inkColor != inkColor ||
        old.wellColor != wellColor;
  }
}

class _TeardropPointerPainter extends CustomPainter {
  const _TeardropPointerPainter({
    required this.fillColor,
    required this.innerDotColor,
    required this.shadowColor,
  });

  final Color fillColor;
  final Color innerDotColor;
  final Color shadowColor;

  Path _buildTeardropPath(Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final topRadius = w * 0.38;
    final domeCenterY = topRadius + 4.0;
    final tipY = h - 4.0;

    return Path()
      ..moveTo(cx, tipY)
      ..cubicTo(
        cx - topRadius * 0.42,
        h * 0.68,
        cx - topRadius,
        domeCenterY + topRadius * 0.55,
        cx - topRadius,
        domeCenterY,
      )
      ..arcToPoint(
        Offset(cx + topRadius, domeCenterY),
        radius: Radius.circular(topRadius),
        clockwise: true,
      )
      ..cubicTo(
        cx + topRadius,
        domeCenterY + topRadius * 0.55,
        cx + topRadius * 0.42,
        h * 0.68,
        cx,
        tipY,
      )
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildTeardropPath(size);

    canvas.save();
    canvas.translate(0, 4);
    final dropShadow = Paint()
      ..color = Color.lerp(fillColor, ClayColors.navy, 0.45)!
          .withValues(alpha: 0.30)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
    canvas.drawPath(path, dropShadow);
    canvas.restore();

    final fillPaint = Paint()
      ..color = fillColor
      ..isAntiAlias = true;
    canvas.drawPath(path, fillPaint);

    final rimPaint = Paint()
      ..color = ClayColors.navy.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..isAntiAlias = true;
    canvas.drawPath(path, rimPaint);

    final dotPaint = Paint()
      ..color = innerDotColor
      ..isAntiAlias = true;
    canvas.drawCircle(
      Offset(size.width / 2, size.width * 0.38 + 4.0),
      5.0,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TeardropPointerPainter old) =>
      old.fillColor != fillColor ||
      old.innerDotColor != innerDotColor ||
      old.shadowColor != shadowColor;
}
