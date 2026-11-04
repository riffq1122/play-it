import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';

class SpinWheelWidget extends StatelessWidget {
  const SpinWheelWidget({
    super.key,
    required this.segments,
    required this.rotationRadians,
    this.highlightedIndex,
  });

  final List<String> segments;
  final double rotationRadians;
  final int? highlightedIndex;

  static const List<Color> _segmentPalette = [
    ClayColors.coralLight,
    ClayColors.amberLight,
    ClayColors.violetLight,
    ClayColors.mintLight,
    ClayColors.skyLight,
    ClayColors.lavenderLight,
    ClayColors.amberMid,
    ClayColors.mintMid,
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wheelSize = math.min(constraints.maxWidth, 280.0);

        return Center(
          child: SizedBox(
            width: wheelSize,
            height: wheelSize + 18,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  bottom: 0,
                  child: ClaySurface(
                    color: ClayColors.white,
                    shadowColor: ClayColors.lavenderDeep,
                    isCircle: true,
                    width: wheelSize,
                    height: wheelSize,
                    padding: const EdgeInsets.all(ClaySpace.s8),
                    child: Transform.rotate(
                      angle: rotationRadians,
                      child: CustomPaint(
                        size: Size.square(wheelSize - 16),
                        painter: _WheelSegmentsPainter(
                          segments: segments,
                          palette: _segmentPalette,
                          inkColor: c.ink,
                          borderColor: ClayColors.navy.withValues(alpha: 0.18),
                          highlightedIndex: highlightedIndex,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: (wheelSize / 2) - 24,
                  child: const ExcludeSemantics(
                    child: ClaySphere(
                      diameter: 48,
                      color: ClayColors.lavenderDeep,
                      icon: Icons.donut_large_rounded,
                      iconSize: 22,
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  child: ExcludeSemantics(
                    child: ClaySurface(
                      color: ClayColors.primary,
                      shadowColor: ClayColors.amberDeep,
                      radius: ClayRadius.sm,
                      padding: const EdgeInsets.symmetric(
                        horizontal: ClaySpace.s10,
                        vertical: ClaySpace.s4,
                      ),
                      child: const Icon(
                        Icons.expand_more_rounded,
                        size: 22,
                        color: ClayColors.navy,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WheelSegmentsPainter extends CustomPainter {
  _WheelSegmentsPainter({
    required this.segments,
    required this.palette,
    required this.inkColor,
    required this.borderColor,
    required this.highlightedIndex,
  });

  final List<String> segments;
  final List<Color> palette;
  final Color inkColor;
  final Color borderColor;
  final int? highlightedIndex;

  @override
  void paint(Canvas canvas, Size size) {
    if (segments.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final sweep = (2 * math.pi) / segments.length;

    final fillPaint = Paint()..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = borderColor;

    // Start so segment 0 is centered at top (-pi/2)
    final startBase = -math.pi / 2 - (sweep / 2);

    for (var i = 0; i < segments.length; i++) {
      final startAngle = startBase + (i * sweep);
      fillPaint.color = palette[i % palette.length];

      canvas.drawArc(rect, startAngle, sweep, true, fillPaint);
      canvas.drawArc(rect, startAngle, sweep, true, borderPaint);

      // Draw segment number label near outer rim
      final midAngle = startAngle + (sweep / 2);
      final labelRadius = radius * 0.68;
      final labelOffset = Offset(
        center.dx + labelRadius * math.cos(midAngle),
        center.dy + labelRadius * math.sin(midAngle),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: '${i + 1}',
          style: ClayText.cardTitleSm.copyWith(color: inkColor),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          labelOffset.dx - (textPainter.width / 2),
          labelOffset.dy - (textPainter.height / 2),
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WheelSegmentsPainter oldDelegate) {
    return oldDelegate.segments != segments ||
        oldDelegate.highlightedIndex != highlightedIndex;
  }
}
