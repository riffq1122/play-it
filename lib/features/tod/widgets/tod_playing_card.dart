import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rive/rive.dart';

import '../../../core/services/app_asset_preloader.dart';
import '../../../core/strings/tod_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_tokens.dart';
import '../models/tod_card.dart';

class TodCardPalette {
  const TodCardPalette({
    required this.coverOuter,
    required this.frontSurface,
    required this.darkAccent,
    required this.labelAsset,
    required this.backAsset,
    required this.frontAsset,
  });

  final Color coverOuter;
  final Color frontSurface;
  final Color darkAccent;
  final String labelAsset;
  final String backAsset;
  final String frontAsset;

  static const truth = TodCardPalette(
    coverOuter: ClayColors.truthLight,
    frontSurface: ClayColors.truthLight,
    darkAccent: ClayColors.truthDark,
    labelAsset: TodStrings.svgLabelTruth,
    backAsset: TodStrings.svgBackTruth,
    frontAsset: TodStrings.svgFrontTruth,
  );

  static const dare = TodCardPalette(
    coverOuter: ClayColors.dareLight,
    frontSurface: ClayColors.dareLight,
    darkAccent: ClayColors.dareDark,
    labelAsset: TodStrings.svgLabelDare,
    backAsset: TodStrings.svgBackDare,
    frontAsset: TodStrings.svgFrontDare,
  );

  static TodCardPalette of(TodType type) =>
      type == TodType.truth ? truth : dare;
}

class TodCardCover extends StatelessWidget {
  const TodCardCover({super.key, required this.type, this.pressed = false});

  final TodType type;
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    final palette = TodCardPalette.of(type);

    return AspectRatio(
      aspectRatio: 243 / 340,
      child: AnimatedScale(
        scale: pressed ? 0.97 : 1.0,
        duration: pressed ? ClayDurations.pressDown : ClayDurations.pressUp,
        curve: Curves.easeOutCubic,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final r = w * (15 / 243);
            return DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(r),
                boxShadow: [
                  BoxShadow(
                    color: palette.darkAccent.withValues(
                      alpha: pressed ? 0.25 : 0.38,
                    ),
                    offset: Offset(0, pressed ? 3 : 8),
                    blurRadius: pressed ? 6 : 14,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(r),
                child: SvgPicture.asset(
                  palette.backAsset,
                  fit: BoxFit.cover,
                  semanticsLabel: type == TodType.truth
                      ? TodStrings.truthLabel
                      : TodStrings.dareLabel,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Rive sparkle overlay shown when card front is revealed.
class TodSparkleOverlay extends StatefulWidget {
  const TodSparkleOverlay({super.key});

  @override
  State<TodSparkleOverlay> createState() => _TodSparkleOverlayState();
}

class _TodSparkleOverlayState extends State<TodSparkleOverlay> {
  Artboard? _artboard;
  SMITrigger? _trigger;

  @override
  void initState() {
    super.initState();
    _loadRive();
  }

  Future<void> _loadRive() async {
    try {
      final cachedFile = AppAssetPreloader.instance.getCachedRive(
        TodStrings.rivSparkle,
      );
      final RiveFile file;
      if (cachedFile != null) {
        file = cachedFile;
      } else {
        final bytes = await rootBundle.load(TodStrings.rivSparkle);
        file = RiveFile.import(bytes);
      }
      final artboard = file.mainArtboard.instance();
      final controller = StateMachineController.fromArtboard(
        artboard,
        'Sparkle',
      );
      if (controller != null) {
        artboard.addController(controller);
        for (final input in controller.inputs) {
          if (input is SMITrigger && input.name == 'trigger') {
            _trigger = input;
            break;
          }
        }
        if (!mounted) return;
        setState(() => _artboard = artboard);
        _trigger?.fire();
      }
    } catch (_) {
      // Rive file not found or malformed - silently skip sparkle
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_artboard == null) return const SizedBox.shrink();
    return Rive(
      artboard: _artboard!,
      fit: BoxFit.cover,
    );
  }
}