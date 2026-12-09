import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/services/app_audio_service.dart';
import '../../features/settings/providers/settings_controller.dart';
import '../../theme/clay_tokens.dart';

class ClayPressable extends StatefulWidget {
  const ClayPressable({
    super.key,
    required this.onTap,
    required this.builder,
    this.semanticLabel,
    this.minTouchSize = ClaySize.minTouch,
    this.tapSfx = SfxType.tap,
  });

  final VoidCallback onTap;
  final Widget Function(BuildContext context, bool pressed) builder;
  final String? semanticLabel;
  final double minTouchSize;
  final SfxType? tapSfx;

  @override
  State<ClayPressable> createState() => _ClayPressableState();
}

class _ClayPressableState extends State<ClayPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _curvedAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: ClayDurations.pressDown,
      reverseDuration: ClayDurations.pressUp,
    );
    _curvedAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _isHapticsEnabled() {
    try {
      return Provider.of<SettingsController>(context, listen: false)
          .hapticsEnabled;
    } on ProviderNotFoundException {
      return true;
    }
  }

  void _handleTapDown(TapDownDetails _) {
    if (_isHapticsEnabled()) {
      HapticFeedback.lightImpact();
    }
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails _) {
    _controller.reverse();
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  void _handleTap() {
    final sfx = widget.tapSfx;
    if (sfx != null) {
      AppAudioService.instance.playSfx(sfx);
    }
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    // Build and cache the clay surface once inside a RepaintBoundary
    Widget content = RepaintBoundary(
      child: widget.builder(context, false),
    );

    if (!reduceMotion) {
      content = AnimatedBuilder(
        animation: _curvedAnimation,
        child: content,
        builder: (context, child) {
          final t = _curvedAnimation.value;
          if (t == 0.0) return child!;
          final scale = 1.0 - (0.05 * t);
          final dy = 2.5 * t;
          return Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(
              scale: scale,
              child: child,
            ),
          );
        },
      );
    }

    final interactive = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: _handleTap,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.minTouchSize,
          minHeight: widget.minTouchSize,
        ),
        child: content,
      ),
    );

    if (widget.semanticLabel != null) {
      return Semantics(
        button: true,
        label: widget.semanticLabel,
        child: interactive,
      );
    }

    return interactive;
  }
}
