import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'clay_tokens.dart';

/// Breakpoint dan ukuran adaptif untuk tata letak Claymorphism.
class ClayResponsive {
  const ClayResponsive({
    required this.width,
    required this.height,
    required this.bottomViewPadding,
  });

  static ClayResponsive of(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final padding = MediaQuery.viewPaddingOf(context);
    return ClayResponsive(
      width: size.width,
      height: size.height,
      bottomViewPadding: padding.bottom,
    );
  }

  final double width;
  final double height;
  final double bottomViewPadding;

  bool get isCompactWidth => width < 360.0;
  bool get isNarrowWidth => width < 340.0;
  bool get isShortHeight => height < 680.0;

  double get horizontalPadding => isCompactWidth ? ClaySpace.s16 : ClaySpace.s20;
  double get topPadding => isShortHeight ? ClaySpace.s16 : ClaySpace.s20;
  double get sectionGap =>
      (isCompactWidth || isShortHeight) ? ClaySpace.s16 : ClaySpace.s20;
  double get gridGap => isCompactWidth ? ClaySpace.s12 : ClaySpace.s14;

  double get logoSize => isNarrowWidth ? 44.0 : 48.0;
  double get logoIconSize => isNarrowWidth ? 22.0 : 24.0;
  double get gameSphereSize => isNarrowWidth ? 42.0 : 48.0;
  double get gameIconSize => isNarrowWidth ? 21.0 : 24.0;
  double get bannerSphereSize => isNarrowWidth ? 40.0 : 44.0;
  double get bannerIconSize => isNarrowWidth ? 20.0 : 22.0;

  double get dockBottomOffset => ClaySpace.s12;
  double get scrollBottomClearance =>
      76.0 + ClaySpace.s12 + math.max(bottomViewPadding, ClaySpace.s16);

  EdgeInsets get pageScrollPadding => EdgeInsets.fromLTRB(
    horizontalPadding,
    topPadding,
    horizontalPadding,
    scrollBottomClearance,
  );
}
