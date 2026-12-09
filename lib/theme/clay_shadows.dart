import 'package:flutter/material.dart';

import 'clay_colors.dart';

class ClayElevation {
  const ClayElevation({required this.outer, required this.inner});

  final List<BoxShadow> outer;
  final List<BoxShadow> inner;

  static final Map<ClayColors, ClayElevation> _raisedCache = {};
  static final Map<ClayColors, ClayElevation> _pressedCache = {};

  static ClayElevation raised(ClayColors c) {
    return _raisedCache.putIfAbsent(
      c,
      () => ClayElevation(
        outer: [
          BoxShadow(
            color: c.shadow.withValues(alpha: 0.28),
            offset: const Offset(0, 6),
            blurRadius: 10,
          ),
          BoxShadow(
            color: c.shadow.withValues(alpha: 0.16),
            offset: const Offset(0, 12),
            blurRadius: 20,
          ),
        ],
        inner: [
          BoxShadow(
            color: c.innerHighlight,
            offset: const Offset(0, 4),
            blurRadius: 6,
          ),
          BoxShadow(
            color: c.innerShade,
            offset: const Offset(0, -5),
            blurRadius: 8,
          ),
        ],
      ),
    );
  }

  static ClayElevation pressed(ClayColors c) {
    return _pressedCache.putIfAbsent(
      c,
      () => ClayElevation(
        outer: [
          BoxShadow(
            color: c.shadow.withValues(alpha: 0.24),
            offset: const Offset(0, 3),
            blurRadius: 6,
          ),
        ],
        inner: [
          BoxShadow(
            color: c.innerHighlight,
            offset: const Offset(0, -2),
            blurRadius: 4,
          ),
          BoxShadow(
            color: c.innerShade,
            offset: const Offset(0, 3),
            blurRadius: 6,
          ),
        ],
      ),
    );
  }
}
