import 'dart:math' as math;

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
class ClaySpinWheel extends StatelessWidget {
  const ClaySpinWheel({
    super.key,
    required this.items,
    required this.angle,
    required this.isSpinning,
    required this.canSpin,
    required this.onSpinTap,
    this.pointerWobble = 0.0,
  });

  final List<SpinWheelItem> items;
  final double angle;
  final bool isSpinning;
  final bool canSpin;
  final VoidCallback onSpinTap;
  final double pointerWobble;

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

        return ClipRect(
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // 1. Roda besar berputar (terpotong rapi di bagian bawah)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onTap: canSpin && !isSpinning ? onSpinTap : null,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      size: Size(availW, availH),
                      painter: _SpinWheelPainter(
                        items: items,
                        angle: angle,
                        center: Offset(cx, cy),
                        radius: radius,
                        hubRadius: effectiveHubRadius,
                        outerRimThickness: outerRimThickness,
                        inkColor: c.ink,
                        wellColor: c.well,
                        shadowColor: c.shadow,
                      ),
                    ),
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
                  child: Transform.rotate(
                    angle: pointerWobble,
                    alignment: const Alignment(0, -0.35),
                    child: CustomPaint(
                      painter: _TeardropPointerPainter(
                        fillColor: ClayColors.lavenderDeep,
                        innerDotColor: ClayColors.white,
                        shadowColor: c.shadow,
                      ),
                    ),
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

class _SpinWheelPainter extends CustomPainter {
  const _SpinWheelPainter({
    required this.items,
    required this.angle,
    required this.center,
    required this.radius,
    required this.hubRadius,
    required this.outerRimThickness,
    required this.inkColor,
    required this.wellColor,
    required this.shadowColor,
  });

  final List<SpinWheelItem> items;
  final double angle;
  final Offset center;
  final double radius;
  final double hubRadius;
  final double outerRimThickness;
  final Color inkColor;
  final Color wellColor;
  final Color shadowColor;

  @override
  void paint(Canvas canvas, Size size) {
    final outerRadius = radius + outerRimThickness;

    // 1. Bayangan lembut di belakang roda
    final wheelShadowPaint = Paint()
      ..color = Color.lerp(ClayColors.lavenderDeep, ClayColors.navy, 0.45)!
          .withValues(alpha: 0.20)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(center.translate(0, 6), outerRadius, wheelShadowPaint);

    // 2. Bingkai cincin luar matte clay (menyerupai cincin tepi pada referensi)
    final rimPaint = Paint()
      ..color = Color.lerp(ClayColors.lavenderMid, wellColor, 0.35)!
      ..isAntiAlias = true;
    canvas.drawCircle(center, outerRadius, rimPaint);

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

    // 3. Gambar tiap segmen juring tanpa garis tebal yang kaku
    for (var i = 0; i < count; i++) {
      final startAngle = baseStart + i * sweep + angle;
      final palette = ClaySpinWheel.paletteForSlice(i, count);

      final slicePaint = Paint()
        ..shader = RadialGradient(
          colors: [palette.light, palette.mid],
          stops: const [0.45, 1.0],
        ).createShader(wheelRect)
        ..isAntiAlias = true;

      canvas.drawArc(wheelRect, startAngle, sweep, true, slicePaint);
    }

    // 4. Bayangan kedalaman tipis di bagian dalam cincin (matte clay inner rim)
    final innerRimStroke = Paint()
      ..color = ClayColors.navy.withValues(alpha: 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..isAntiAlias = true;
    canvas.drawCircle(center, radius - 1.0, innerRimStroke);

    // 5. Teks radial sejajar jari-jari di setiap segmen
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
      final midAngle = baseStart + (i + 0.5) * sweep + angle;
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
  bool shouldRepaint(covariant _SpinWheelPainter old) {
    return old.angle != angle ||
        old.items != items ||
        old.radius != radius ||
        old.center != center ||
        old.hubRadius != hubRadius;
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

    // Bayangan lembut clay di bawah penunjuk
    canvas.save();
    canvas.translate(0, 4);
    final dropShadow = Paint()
      ..color = Color.lerp(fillColor, ClayColors.navy, 0.45)!
          .withValues(alpha: 0.30)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawPath(path, dropShadow);
    canvas.restore();

    // Badan penunjuk matte clay
    final fillPaint = Paint()
      ..color = fillColor
      ..isAntiAlias = true;
    canvas.drawPath(path, fillPaint);

    // Bibir bawah 3D tipis (matte clay rim)
    final rimPaint = Paint()
      ..color = ClayColors.navy.withValues(alpha: 0.16)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..isAntiAlias = true;
    canvas.drawPath(path, rimPaint);

    // Titik putih kecil di pusat kubah atas sebagai detail clay
    final dotPaint = Paint()
      ..color = innerDotColor
      ..isAntiAlias = true;
    canvas.drawCircle(Offset(size.width / 2, size.width * 0.38 + 4.0), 5.0, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _TeardropPointerPainter old) =>
      old.fillColor != fillColor ||
      old.innerDotColor != innerDotColor ||
      old.shadowColor != shadowColor;
}
