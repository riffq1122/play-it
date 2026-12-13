import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

import '../../../theme/clay_colors.dart';

/// Dadu 3D murni berbasis transformasi matriks 3D & perspektif (tanpa library 3D eksternal).
///
/// Pasangan sisi berhadapan selalu berjumlah 7:
/// - Depan (`1`) <-> Belakang (`6`)
/// - Atas (`2`) <-> Bawah (`5`)
/// - Kanan (`3`) <-> Kiri (`4`)
class LudoDice3D extends StatefulWidget {
  const LudoDice3D({
    super.key,
    required this.value,
    required this.rollId,
    required this.isAnimating,
    this.size = 32.0,
    this.spinDuration = const Duration(milliseconds: 950),
  });

  /// Nilai dadu target (`1..6`), atau `null` jika belum dilempar pada giliran ini.
  final int? value;

  /// Penanda sekuens lemparan agar angka berulang (mis. 6 lalu 6) tetap memicu putaran.
  final int rollId;

  /// Apakah fase game sedang `LudoPhase.animating`.
  final bool isAnimating;

  /// Panjang rusuk kubus 3D dalam piksel logis.
  final double size;

  /// Durasi putaran dadu (±0,8–1,2 detik).
  final Duration spinDuration;

  /// Pasangan sisi berhadapan pada kubus (masing-masing berjumlah 7).
  static const List<(int, int)> oppositeFacePairs = [
    (1, 6),
    (2, 5),
    (3, 4),
  ];

  /// Sudut rotasi dasar `(rx, ry)` yang menempatkan sisi [face] (`1..6`) tepat di depan kamera (`-Z`).
  static (double, double) baseAnglesForFace(int face) {
    return switch (face) {
      1 => (0.0, 0.0),
      6 => (0.0, math.pi),
      2 => (math.pi / 2, 0.0),
      5 => (-math.pi / 2, 0.0),
      3 => (0.0, math.pi / 2),
      4 => (0.0, -math.pi / 2),
      _ => (0.0, 0.0),
    };
  }

  /// Matriks lokal sisi [face] (`1..6`) dari titik pusat kubus dengan setengah rusuk [half].
  static Matrix4 localFaceMatrix(int face, double half) {
    final translateFront = Matrix4.translationValues(0.0, 0.0, -half);
    return switch (face) {
      1 => translateFront,
      6 => Matrix4.rotationY(math.pi)..multiply(translateFront),
      2 => Matrix4.rotationX(-math.pi / 2)..multiply(translateFront),
      5 => Matrix4.rotationX(math.pi / 2)..multiply(translateFront),
      3 => Matrix4.rotationY(-math.pi / 2)..multiply(translateFront),
      4 => Matrix4.rotationY(math.pi / 2)..multiply(translateFront),
      _ => translateFront,
    };
  }

  /// Menghitung sisi mana (`1..6`) yang berada paling depan (nilai Z terkecil di ruang kamera)
  /// untuk sudut rotasi `(rx, ry, rz)`.
  static int frontFaceForAngles(double rx, double ry, [double rz = 0.0]) {
    final world = _buildWorldRotation(rx, ry, rz);
    var minZ = double.infinity;
    var frontFace = 1;
    for (var face = 1; face <= 6; face++) {
      final m = world.clone()..multiply(localFaceMatrix(face, 1.0));
      final centerZ = m.entry(2, 3);
      if (centerZ < minZ) {
        minZ = centerZ;
        frontFace = face;
      }
    }
    return frontFace;
  }

  static Matrix4 _buildWorldRotation(
    double rx,
    double ry,
    double rz, {
    double tiltFactor = 1.0,
  }) {
    // Sedikit kemiringan perspektif tetap (~9 derajat) agar volume 3D kubus terlihat jelas
    // selama putaran, lalu dilandaikan ke 0 di akhir spin agar mendarat mulus ke wajah 2D.
    final viewTilt = Matrix4.rotationX(-0.16 * tiltFactor)
      ..rotateY(0.16 * tiltFactor);
    final spin = Matrix4.rotationX(rx)
      ..rotateY(ry)
      ..rotateZ(rz);
    return viewTilt..multiply(spin);
  }

  @override
  State<LudoDice3D> createState() => _LudoDice3DState();
}

class _LudoDice3DState extends State<LudoDice3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  int _displayedFace = 1;
  double _startRx = 0.0;
  double _startRy = 0.0;
  double _startRz = 0.0;
  double _currentRx = 0.0;
  double _currentRy = 0.0;
  double _currentRz = 0.0;
  double _endRx = 0.0;
  double _endRy = 0.0;
  double _endRz = 0.0;
  late List<Widget> _cachedPipsLayers;
  late double _cachedPipsSize;

  List<Widget> _buildPipsCache(double size) {
    return List<Widget>.generate(
      6,
      (i) => _DicePipsLayer(faceValue: i + 1, size: size),
      growable: false,
    );
  }

  @override
  void initState() {
    super.initState();
    _displayedFace = widget.value ?? 1;
    final (bx, by) = LudoDice3D.baseAnglesForFace(_displayedFace);
    _currentRx = bx;
    _currentRy = by;
    _currentRz = 0.0;
    _cachedPipsSize = widget.size;
    _cachedPipsLayers = _buildPipsCache(widget.size);

    _controller = AnimationController(
      vsync: this,
      duration: widget.spinDuration,
    )..addStatusListener(_onStatus);

    if (widget.isAnimating && widget.value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.isAnimating && widget.value != null) {
          _triggerRoll(
            widget.value!,
            reduceMotion: MediaQuery.disableAnimationsOf(context),
          );
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant LudoDice3D oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.spinDuration != oldWidget.spinDuration) {
      _controller.duration = widget.spinDuration;
    }
    if ((widget.size - _cachedPipsSize).abs() > 0.01) {
      _cachedPipsSize = widget.size;
      _cachedPipsLayers = _buildPipsCache(widget.size);
    }

    if (widget.rollId != oldWidget.rollId && widget.value != null) {
      _triggerRoll(
        widget.value!,
        reduceMotion: MediaQuery.disableAnimationsOf(context),
      );
    } else if (widget.value != null &&
        widget.value != _displayedFace &&
        !widget.isAnimating) {
      _snapToFace(widget.value!);
    }
  }

  void _snapToFace(int face) {
    _controller.stop();
    final (bx, by) = LudoDice3D.baseAnglesForFace(face);
    setState(() {
      _displayedFace = face;
      _currentRx = bx;
      _currentRy = by;
      _currentRz = 0.0;
    });
  }

  double _nextSpinAngle(double current, double targetMod, int extraTurns) {
    const twoPi = 2 * math.pi;
    final baseMultiple = (current / twoPi).floor() * twoPi;
    var candidate = baseMultiple + targetMod;
    while (candidate <= current + 0.05) {
      candidate += twoPi;
    }
    return candidate + (extraTurns * twoPi);
  }

  void _triggerRoll(int targetFace, {required bool reduceMotion}) {
    _displayedFace = targetFace;
    if (reduceMotion || widget.spinDuration == Duration.zero) {
      _snapToFace(targetFace);
      return;
    }

    final (bx, by) = LudoDice3D.baseAnglesForFace(targetFace);
    _startRx = _currentRx;
    _startRy = _currentRy;
    _startRz = _currentRz;

    // Putar pada beberapa sumbu (X, Y, Z) lalu mendarat presisi pada rotasi targetFace
    _endRx = _nextSpinAngle(_currentRx, bx, 2);
    _endRy = _nextSpinAngle(_currentRy, by, 2);
    _endRz = _nextSpinAngle(_currentRz, 0.0, 1);

    setState(() {
      _controller.forward(from: 0.0);
    });
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      final (bx, by) = LudoDice3D.baseAnglesForFace(_displayedFace);
      setState(() {
        _currentRx = bx;
        _currentRy = by;
        _currentRz = 0.0;
      });
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_onStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubeSize = widget.size;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (!_controller.isAnimating) {
            return _buildFlat2DFace(cubeSize);
          }
          final t = Curves.easeOutQuart.transform(_controller.value);
          _currentRx = lerpDouble(_startRx, _endRx, t)!;
          _currentRy = lerpDouble(_startRy, _endRy, t)!;
          _currentRz = lerpDouble(_startRz, _endRz, t)!;
          return _buildSpinning3DCube(cubeSize);
        },
      ),
    );
  }

  Widget _buildFlat2DFace(double cubeSize) {
    return SizedBox(
      width: cubeSize,
      height: cubeSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          KeyedSubtree(
            key: ValueKey('dice_face_$_displayedFace'),
            child: _FlatDice2DFace(
              faceValue: _displayedFace,
              size: cubeSize,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpinning3DCube(double cubeSize) {
    final half = cubeSize / 2.0;
    final rawProgress = _controller.value.clamp(0.0, 1.0);
    final double tiltFactor;
    if (rawProgress <= 0.80) {
      tiltFactor = 1.0;
    } else {
      final blend = ((rawProgress - 0.80) / 0.20).clamp(0.0, 1.0);
      tiltFactor = 1.0 - Curves.easeOut.transform(blend);
    }

    final worldRotation = LudoDice3D._buildWorldRotation(
      _currentRx,
      _currentRy,
      _currentRz,
      tiltFactor: tiltFactor,
    );
    final perspective = Matrix4.identity()..setEntry(3, 2, 0.0032);

    // Hitung transformasi & kedalaman Z ke-6 sisi kubus, lalu urutkan dari Z terjauh ke terdekat
    final faceEntries = <_RenderedCubeFace>[];
    for (var face = 1; face <= 6; face++) {
      final faceWorld = worldRotation.clone()
        ..multiply(LudoDice3D.localFaceMatrix(face, half));
      final centerZ = faceWorld.entry(2, 3);
      final fullTransform = perspective.clone()..multiply(faceWorld);

      // Pencahayaan lembut berdasarkan kedalaman sisi agar efek kubus 3D makin tegas
      final depthRatio = ((-centerZ / half) + 1.0) / 2.0; // 0 (belakang) .. 1 (depan)
      final shadeFactor = (1.0 - depthRatio) * 0.18;

      faceEntries.add(
        _RenderedCubeFace(
          faceValue: face,
          zDepth: centerZ,
          transform: fullTransform,
          shadeAlpha: shadeFactor.clamp(0.0, 0.22),
        ),
      );
    }

    // Z terbesar (paling jauh) digambar lebih dulu; Z terkecil (paling dekat ke layar) digambar paling akhir
    faceEntries.sort((a, b) => b.zDepth.compareTo(a.zDepth));

    return SizedBox(
      width: cubeSize,
      height: cubeSize,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          for (final entry in faceEntries)
            Transform(
              key: ValueKey('dice_face_${entry.faceValue}'),
              alignment: Alignment.center,
              transform: entry.transform,
              child: _CubeFaceWidget(
                size: cubeSize,
                shadeAlpha: entry.shadeAlpha,
                pipsChild: _cachedPipsLayers[entry.faceValue - 1],
              ),
            ),
        ],
      ),
    );
  }
}

class _RenderedCubeFace {
  const _RenderedCubeFace({
    required this.faceValue,
    required this.zDepth,
    required this.transform,
    required this.shadeAlpha,
  });

  final int faceValue;
  final double zDepth;
  final Matrix4 transform;
  final double shadeAlpha;
}

class _FlatDice2DFace extends StatelessWidget {
  const _FlatDice2DFace({
    required this.faceValue,
    required this.size,
  });

  final int faceValue;
  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.20;
    final innerRadius = math.max(0.0, radius - 1.4);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: ClayColors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: ClayColors.navy.withValues(alpha: 0.34),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: ClayColors.navy.withValues(alpha: 0.14),
            offset: const Offset(0, 2),
            blurRadius: 3,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(innerRadius),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: size * 0.16,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      ClayColors.navy.withValues(alpha: 0.0),
                      ClayColors.navy.withValues(alpha: 0.11),
                    ],
                  ),
                ),
              ),
            ),
            _DicePipsLayer(
              faceValue: faceValue,
              size: size,
              onePipRatio: 0.26,
              otherPipRatio: 0.19,
            ),
          ],
        ),
      ),
    );
  }
}

class _CubeFaceWidget extends StatelessWidget {
  const _CubeFaceWidget({
    required this.size,
    required this.shadeAlpha,
    required this.pipsChild,
  });

  final double size;
  final double shadeAlpha;
  final Widget pipsChild;

  @override
  Widget build(BuildContext context) {
    final faceColor = Color.lerp(
      ClayColors.white,
      ClayColors.navy,
      shadeAlpha,
    )!;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: faceColor,
        borderRadius: BorderRadius.circular(size * 0.16),
        border: Border.all(
          color: ClayColors.navy.withValues(alpha: 0.28),
          width: 1.2,
        ),
      ),
      child: pipsChild,
    );
  }
}

class _DicePipsLayer extends StatelessWidget {
  const _DicePipsLayer({
    required this.faceValue,
    required this.size,
    this.onePipRatio = 0.24,
    this.otherPipRatio = 0.185,
  });

  final int faceValue;
  final double size;
  final double onePipRatio;
  final double otherPipRatio;

  // Posisi titik dadu pada grid 3x3 (-1, 0, +1) tanpa library gambar
  static List<(double, double)> _pipAlignments(int value) {
    const l = -0.62;
    const m = 0.0;
    const r = 0.62;
    const t = -0.62;
    const b = 0.62;

    return switch (value) {
      1 => const [(m, m)],
      2 => const [(l, t), (r, b)],
      3 => const [(l, t), (m, m), (r, b)],
      4 => const [(l, t), (r, t), (l, b), (r, b)],
      5 => const [(l, t), (r, t), (m, m), (l, b), (r, b)],
      6 => const [(l, t), (r, t), (l, m), (r, m), (l, b), (r, b)],
      _ => const [],
    };
  }

  @override
  Widget build(BuildContext context) {
    final pipSize = faceValue == 1 ? size * onePipRatio : size * otherPipRatio;
    final pipColor = faceValue == 1 ? ClayColors.red : ClayColors.navy;
    final alignments = _pipAlignments(faceValue);

    return Stack(
      children: [
        for (final (ax, ay) in alignments)
          Align(
            alignment: Alignment(ax, ay),
            child: Container(
              width: pipSize,
              height: pipSize,
              decoration: BoxDecoration(
                color: pipColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}
