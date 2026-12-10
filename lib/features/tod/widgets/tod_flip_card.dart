import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/services/app_audio_service.dart';
import '../../../core/strings/tod_strings.dart';
import '../../../theme/clay_text.dart';
import '../models/tod_card.dart';
import 'tod_playing_card.dart';

/// Front side of the TOD card using SVG frame + text overlay.
class TodCardFront extends StatelessWidget {
  const TodCardFront({super.key, required this.prompt});

  final TodPrompt prompt;

  @override
  Widget build(BuildContext context) {
    final palette = TodCardPalette.of(prompt.type);
    final tag = prompt.type == TodType.truth
        ? TodStrings.truthLabel.toUpperCase()
        : TodStrings.dareLabel.toUpperCase();

    return Semantics(
      liveRegion: true,
      label: TodStrings.revealedCardSemanticLabel(tag, prompt.text),
      child: AspectRatio(
        aspectRatio: 243 / 340,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final r = w * (15 / 243);
            final contentPad = w * (38 / 243);
            final tagPad = w * (12 / 243);
            final gap = w * (8 / 243);

            return DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(r),
                boxShadow: [
                  BoxShadow(
                    color: palette.darkAccent.withValues(alpha: 0.36),
                    offset: const Offset(0, 10),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(r),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    SvgPicture.asset(
                      palette.frontAsset,
                      fit: BoxFit.cover,
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: contentPad,
                        vertical: tagPad,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            tag,
                            style: ClayText.todTag.copyWith(
                              color: palette.darkAccent,
                            ),
                          ),
                          SizedBox(height: gap),
                          Flexible(
                            child: SingleChildScrollView(
                              physics: const BouncingScrollPhysics(),
                              child: Text(
                                prompt.text,
                                textAlign: TextAlign.center,
                                style: ClayText.todPrompt.copyWith(
                                  color: palette.darkAccent,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Flip card with 3D perspective, scale pop, and press feedback.
class TodFlipCard extends StatefulWidget {
  const TodFlipCard({super.key, required this.prompt});

  final TodPrompt prompt;

  @override
  State<TodFlipCard> createState() => _TodFlipCardState();
}

class _TodFlipCardState extends State<TodFlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );

  bool _pressed = false;

  @override
  void didUpdateWidget(covariant TodFlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.prompt != widget.prompt) {
      _controller.value = 0.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    if (_controller.isAnimating) return;
    if (_controller.value < 0.5) {
      HapticFeedback.lightImpact();
      AppAudioService.instance.playSfx(SfxType.cardFlip);
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1.0;
      } else {
        _controller.forward();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cachedFront = RepaintBoundary(
      child: TodCardFront(prompt: widget.prompt),
    );
    final cachedBack = RepaintBoundary(
      child: TodCardCover(type: widget.prompt.type, pressed: _pressed),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        if (_controller.value < 0.5) setState(() => _pressed = true);
      },
      onTapUp: (_) {
        if (_pressed) setState(() => _pressed = false);
        _flip();
      },
      onTapCancel: () {
        if (_pressed) setState(() => _pressed = false);
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          final showFront = t >= 0.5;

          // Scale pop: 1.0 at start, peaks at 1.06 around middle, eases back to 1.0
          final scalePop = 1.0 + 0.06 * math.sin(t * math.pi);
          final scale = _pressed ? 0.97 : scalePop;

          // Rotation angle: 0 -> pi (0 to 180 deg)
          final angle = t * math.pi;
          final rotateY = showFront ? angle - math.pi : angle;

          return Transform.scale(
            scale: scale,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0012)
                ..rotateY(rotateY),
              child: showFront ? cachedFront : cachedBack,
            ),
          );
        },
      ),
    );
  }
}