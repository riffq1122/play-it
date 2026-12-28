import 'dart:async';

import 'package:flutter_svg/flutter_svg.dart';

import '../strings/app_strings.dart';
import '../strings/tod_strings.dart';
import 'app_audio_service.dart';

/// Immutable snapshot of splash preloading progress.
class PreloadProgress {
  const PreloadProgress({
    required this.progress,
    required this.label,
  });

  /// Normalized progress in [0.0, 1.0].
  final double progress;

  /// Human-readable Indonesian status label shown during loading.
  final String label;
}

/// Preloads and caches all vector SVG graphics at startup
/// so gameplay transitions and in-game animations run smoothly without jank.
class AppAssetPreloader {
  AppAssetPreloader._();

  static final AppAssetPreloader instance = AppAssetPreloader._();

  /// All SVG assets used across the app (logo, Truth or Dare, Hand Slap).
  static const List<String> svgAssets = [
    'assets/svg/app_logo.svg',
    'assets/svg/app_logo_wordmark.svg',
    TodStrings.svgBackDare,
    TodStrings.svgBackTruth,
    TodStrings.svgFrontTruth,
    TodStrings.svgFrontDare,
    TodStrings.svgLabelTruth,
    TodStrings.svgLabelDare,
    'assets/svg/hs_water_bg.svg',
    'assets/svg/hs_spiderweb.svg',
    'assets/svg/hs_fish.svg',
    'assets/svg/hs_stars.svg',
    'assets/svg/hs_paw_tl.svg',
    'assets/svg/hs_paw_tr.svg',
    'assets/svg/hs_paw_bl.svg',
    'assets/svg/hs_paw_br.svg',
    'assets/svg/hs_btn_red.svg',
    'assets/svg/hs_btn_green.svg',
    'assets/svg/hs_btn_blue.svg',
    'assets/svg/hs_btn_yellow.svg',
  ];

  bool _isPreloaded = false;

  /// Whether all assets have already been preloaded in this session.
  bool get isPreloaded => _isPreloaded;

  /// Preloads all SVG vectors into [svg.cache].
  Future<void> preloadAll({
    void Function(PreloadProgress progress)? onProgress,
    Duration minDuration = const Duration(milliseconds: 1100),
  }) async {
    if (_isPreloaded) {
      onProgress?.call(
        PreloadProgress(progress: 1.0, label: AppStrings.splashReadyToPlay),
      );
      return;
    }

    final stopwatch = Stopwatch()..start();
    final totalSteps = svgAssets.length;
    var completed = 0;

    // Hangatkan cache SFX & SoundPool secara paralel agar tidak memblokir UI Splash.
    unawaited(AppAudioService.instance.preloadSfx());

    void emit(String label) {
      final value = totalSteps == 0 ? 1.0 : (completed / totalSteps).clamp(0.0, 1.0);
      onProgress?.call(PreloadProgress(progress: value, label: label));
    }

    emit(AppStrings.splashPreparingAssets);

    // Pre-decode all SVG vectors into flutter_svg's in-memory picture cache
    for (var i = 0; i < svgAssets.length; i++) {
      final path = svgAssets[i];
      try {
        final loader = SvgAssetLoader(path);
        await svg.cache.putIfAbsent(
          loader.cacheKey(null),
          () => loader.loadBytes(null),
        );
      } on Object {
        // Skip any missing SVG safely.
      }
      completed++;
      final label = i < 8
          ? AppStrings.splashLoadingCards
          : AppStrings.splashLoadingArena;
      emit(label);
      // Yield to UI thread so splash animations stay smooth.
      await Future<void>.delayed(Duration.zero);
    }

    // Ensure the loading bar transition feels smooth and readable
    final remaining = minDuration - stopwatch.elapsed;
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }

    _isPreloaded = true;
    onProgress?.call(
      PreloadProgress(progress: 1.0, label: AppStrings.splashReadyToPlay),
    );
  }
}
