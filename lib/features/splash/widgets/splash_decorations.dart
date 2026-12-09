import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Crisp vector sunburst wheel matching the purple-and-gray splash centerpiece.
class SplashSunburstWheelPainter extends CustomPainter {
  const SplashSunburstWheelPainter({
    this.rayCount = 24,
  });

  final int rayCount;

  static const Color outerRingColor = Color(0xFF662483);
  static const Color magentaRayColor = Color(0xFFD45DF5);
  static const Color grayRayColor = Color(0xFFDFDFDF);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) / 2;
    final ringThickness = outerRadius * 0.115;
    final innerRadius = outerRadius - ringThickness;

    // 1. Clip inner circle and draw alternating radial rays
    canvas.save();
    final innerClip = Path()
      ..addOval(Rect.fromCircle(center: center, radius: innerRadius));
    canvas.clipPath(innerClip);

    final sweep = (2 * math.pi) / rayCount;
    final paintMagenta = Paint()..color = magentaRayColor;
    final paintGray = Paint()..color = grayRayColor;
    final rect = Rect.fromCircle(center: center, radius: innerRadius + 2);

    for (var i = 0; i < rayCount; i++) {
      final startAngle = i * sweep;
      canvas.drawArc(
        rect,
        startAngle,
        sweep + 0.008,
        true,
        i.isEven ? paintMagenta : paintGray,
      );
    }

    // Small deep purple hub dot in the very center
    canvas.drawCircle(
      center,
      innerRadius * 0.09,
      Paint()..color = outerRingColor,
    );
    canvas.restore();

    // 2. Thick deep purple outer ring
    final ringPaint = Paint()
      ..color = outerRingColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringThickness;
    canvas.drawCircle(center, outerRadius - ringThickness / 2, ringPaint);
  }

  @override
  bool shouldRepaint(covariant SplashSunburstWheelPainter oldDelegate) =>
      oldDelegate.rayCount != rayCount;
}

/// Organic dripping golden-yellow slime hanging below the sunburst wheel.
class SplashYellowDripsPainter extends CustomPainter {
  const SplashYellowDripsPainter();

  static const Color dripColor = Color(0xFFF9B84A);
  static const Color dripShadowColor = Color(0x22000000);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      // Rightmost short drip
      ..lineTo(w * 0.96, h * 0.42)
      ..cubicTo(w * 0.96, h * 0.62, w * 0.86, h * 0.62, w * 0.86, h * 0.44)
      ..cubicTo(w * 0.86, h * 0.34, w * 0.81, h * 0.34, w * 0.81, h * 0.48)
      // Tall right-center drip
      ..lineTo(w * 0.80, h * 0.78)
      ..cubicTo(w * 0.80, h * 0.92, w * 0.72, h * 0.92, w * 0.72, h * 0.78)
      ..lineTo(w * 0.71, h * 0.56)
      ..cubicTo(w * 0.71, h * 0.46, w * 0.65, h * 0.46, w * 0.65, h * 0.56)
      // Mid-right medium drip
      ..lineTo(w * 0.64, h * 0.68)
      ..cubicTo(w * 0.64, h * 0.80, w * 0.56, h * 0.80, w * 0.56, h * 0.66)
      ..cubicTo(w * 0.56, h * 0.48, w * 0.49, h * 0.48, w * 0.49, h * 0.60)
      // Longest center-left drip
      ..lineTo(w * 0.47, h * 0.89)
      ..cubicTo(w * 0.47, h * 1.02, w * 0.35, h * 1.02, w * 0.35, h * 0.88)
      ..lineTo(w * 0.34, h * 0.54)
      ..cubicTo(w * 0.34, h * 0.42, w * 0.27, h * 0.42, w * 0.27, h * 0.52)
      // Short left-mid drip
      ..lineTo(w * 0.26, h * 0.62)
      ..cubicTo(w * 0.26, h * 0.73, w * 0.19, h * 0.73, w * 0.19, h * 0.60)
      ..cubicTo(w * 0.19, h * 0.44, w * 0.13, h * 0.44, w * 0.13, h * 0.54)
      // Leftmost medium-tall drip
      ..lineTo(w * 0.12, h * 0.68)
      ..cubicTo(w * 0.12, h * 0.82, w * 0.02, h * 0.82, w * 0.02, h * 0.66)
      ..lineTo(0, 0)
      ..close();

    // Soft offset shadow
    canvas.save();
    canvas.translate(0, h * 0.035);
    canvas.drawPath(path, Paint()..color = dripShadowColor);
    canvas.restore();

    // Main golden-yellow fill
    canvas.drawPath(path, Paint()..color = dripColor);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Blue rounded die showing 5 white pips.
class SplashDicePainter extends CustomPainter {
  const SplashDicePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(size.width * 0.14),
    );

    canvas.drawRRect(rrect, Paint()..color = const Color(0xFF4A80E8));

    final pipPaint = Paint()..color = Colors.white;
    final r = size.width * 0.09;
    final pips = [
      Offset(size.width * 0.25, size.height * 0.25),
      Offset(size.width * 0.75, size.height * 0.25),
      Offset(size.width * 0.50, size.height * 0.50),
      Offset(size.width * 0.25, size.height * 0.75),
      Offset(size.width * 0.75, size.height * 0.75),
    ];
    for (final p in pips) {
      canvas.drawCircle(p, r, pipPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Board-game pawn (used for both top-right yellow and bottom-left green pawns).
class SplashPawnPainter extends CustomPainter {
  const SplashPawnPainter({
    required this.color,
    this.withShadow = false,
  });

  final Color color;
  final bool withShadow;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final headCenter = Offset(w * 0.5, h * 0.25);
    final headRadius = w * 0.29;

    final bodyPath = Path()
      ..moveTo(w * 0.35, h * 0.42)
      ..lineTo(w * 0.65, h * 0.42)
      ..lineTo(w * 0.84, h * 0.90)
      ..quadraticBezierTo(w * 0.86, h * 0.98, w * 0.76, h * 0.98)
      ..lineTo(w * 0.24, h * 0.98)
      ..quadraticBezierTo(w * 0.14, h * 0.98, w * 0.16, h * 0.90)
      ..close();

    if (withShadow) {
      final shadowPaint = Paint()..color = const Color(0x20000000);
      canvas.save();
      canvas.translate(2, 4);
      canvas.drawPath(bodyPath, shadowPaint);
      canvas.drawCircle(headCenter, headRadius, shadowPaint);
      canvas.restore();
    }

    final fillPaint = Paint()..color = color;
    canvas.drawPath(bodyPath, fillPaint);
    canvas.drawCircle(headCenter, headRadius, fillPaint);
  }

  @override
  bool shouldRepaint(covariant SplashPawnPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.withShadow != withShadow;
}

/// Stylized royal-blue playing card peeking from the bottom-right edge.
class SplashCardPainter extends CustomPainter {
  const SplashCardPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final outerRect = Rect.fromLTWH(0, 0, w, h);
    final outerRRect = RRect.fromRectAndRadius(
      outerRect,
      Radius.circular(w * 0.12),
    );

    // Drop shadow
    canvas.save();
    canvas.translate(-2, 5);
    canvas.drawRRect(outerRRect, Paint()..color = const Color(0x22000000));
    canvas.restore();

    // Bright blue card frame
    canvas.drawRRect(outerRRect, Paint()..color = const Color(0xFF5A8AF2));

    // Dark navy inner face
    final inset = w * 0.08;
    final innerRect = Rect.fromLTWH(
      inset,
      inset,
      w - inset * 2,
      h - inset * 2,
    );
    final innerRRect = RRect.fromRectAndRadius(
      innerRect,
      Radius.circular(w * 0.08),
    );
    canvas.drawRRect(innerRRect, Paint()..color = const Color(0xFF20448E));

    // Small top notch decoration matching the mockup
    final notchPath = Path()
      ..moveTo(w * 0.40, inset)
      ..lineTo(w * 0.60, inset)
      ..lineTo(w * 0.50, inset + h * 0.08)
      ..close();
    canvas.drawPath(notchPath, Paint()..color = const Color(0xFF5A8AF2));

    // Corner decorative pips
    final pipPaint = Paint()..color = const Color(0xFF162C63);
    canvas.drawCircle(Offset(w * 0.16, h * 0.12), w * 0.04, pipPaint);
    canvas.drawCircle(Offset(w * 0.16, h * 0.88), w * 0.04, pipPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Red-framed trapezoid board-game corner at the bottom of the splash screen.
class SplashBottomBoardPainter extends CustomPainter {
  const SplashBottomBoardPainter();

  static const Color redFrame = Color(0xFFE5484D);
  static const Color boardSurface = Color(0xFFDDDDDD);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Outer red trapezoid
    final outerPath = Path()
      ..moveTo(-w * 0.04, 0)
      ..lineTo(w * 1.04, 0)
      ..lineTo(w * 1.04, h)
      ..lineTo(w * 0.14, h)
      ..close();
    canvas.drawPath(outerPath, Paint()..color = redFrame);

    // Inner light gray surface
    final padTop = h * 0.28;
    final innerPath = Path()
      ..moveTo(w * 0.06, padTop)
      ..lineTo(w * 1.04, padTop)
      ..lineTo(w * 1.04, h)
      ..lineTo(w * 0.23, h)
      ..close();
    canvas.drawPath(innerPath, Paint()..color = boardSurface);

    // Red board ovals
    final dotPaint = Paint()..color = redFrame;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.30, h * 0.44),
        width: w * 0.21,
        height: h * 0.16,
      ),
      dotPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.48, h * 0.92),
        width: w * 0.21,
        height: h * 0.16,
      ),
      dotPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 1.00, h * 0.44),
        width: w * 0.18,
        height: h * 0.16,
      ),
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
