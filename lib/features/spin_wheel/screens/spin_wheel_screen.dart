import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/app_audio_service.dart';
import '../../../core/strings/spin_wheel_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../settings/providers/settings_controller.dart';
import '../models/spin_wheel_models.dart';
import '../providers/spin_wheel_controller.dart';
import '../widgets/clay_spin_wheel.dart';

class SpinWheelScreen extends StatefulWidget {
  const SpinWheelScreen({super.key});

  @override
  State<SpinWheelScreen> createState() => _SpinWheelScreenState();
}

class _SpinWheelScreenState extends State<SpinWheelScreen>
    with TickerProviderStateMixin {
  static const _spinDuration = Duration(milliseconds: 3000);
  // Kurva deselerasi fisik yang mulus tanpa ekor merayap sub-pixel di akhir putaran.
  static const _spinCurve = Cubic(0.18, 0.72, 0.28, 1.0);

  late final AnimationController _spinController = AnimationController(
    vsync: this,
    duration: _spinDuration,
  );

  late final AnimationController _wobbleController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 140),
  );

  final ValueNotifier<double> _wheelAngleNotifier = ValueNotifier<double>(0.0);
  final ValueNotifier<double> _pointerWobbleNotifier = ValueNotifier<double>(
    0.0,
  );
  final ValueNotifier<int> _currentSliceIndexNotifier = ValueNotifier<int>(0);
  double _startAngle = 0.0;
  double _targetAngle = 0.0;
  bool _isSpinning = false;
  int _lastTickIndex = 0;
  SpinWheelItem? _lastResult;
  List<SpinWheelItem> _spinningItems = const [];
  bool _spinHapticsEnabled = true;
  bool _spinReduceMotion = false;

  @override
  void initState() {
    super.initState();
    _spinController.addListener(_onSpinTick);
    _wobbleController.addListener(() {
      if (!mounted) return;
      final t = _wobbleController.value;
      // Gerakan kecil memantul saat batas segmen melewati penunjuk (tanpa setState seluruh layar).
      _pointerWobbleNotifier.value =
          -0.18 * (1.0 - t) * (t < 0.5 ? (t * 2) : ((1 - t) * 2));
    });
  }

  @override
  void dispose() {
    _spinController.removeListener(_onSpinTick);
    _spinController.dispose();
    _wobbleController.dispose();
    _wheelAngleNotifier.dispose();
    _pointerWobbleNotifier.dispose();
    _currentSliceIndexNotifier.dispose();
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

  void _onSpinTick() {
    if (!mounted || !_isSpinning || _spinningItems.isEmpty) return;
    final t = _spinCurve.transform(_spinController.value);
    final nextAngle = _startAngle + (_targetAngle - _startAngle) * t;
    final currentIdx = SpinWheelController.sliceIndexAtAngle(
      nextAngle,
      _spinningItems.length,
    );

    if (currentIdx != _lastTickIndex) {
      _lastTickIndex = currentIdx;
      _currentSliceIndexNotifier.value = currentIdx;
      AppAudioService.instance.playSfx(SfxType.tick);
      if (_spinHapticsEnabled) {
        HapticFeedback.selectionClick();
      }
      if (!_spinReduceMotion) {
        _wobbleController.forward(from: 0.0);
      }
    }

    _wheelAngleNotifier.value = nextAngle;
  }

  void _startSpin() {
    final controller = context.read<SpinWheelController>();
    final items = controller.activeItems;
    if (_isSpinning || items.length < SpinWheelController.minItems) return;

    final currentAngle = _wheelAngleNotifier.value;
    final plan = controller.computeNextSpinTarget(
      currentAngle: currentAngle,
      itemCount: items.length,
      items: items,
    );
    final landedItem = items[plan.targetIndex];

    if (MediaQuery.disableAnimationsOf(context)) {
      AppAudioService.instance.playSfx(SfxType.victory);
      _wheelAngleNotifier.value = plan.targetAngle;
      _currentSliceIndexNotifier.value = plan.targetIndex;
      setState(() {
        _lastResult = landedItem;
        _isSpinning = false;
      });
      _showResultDialog(landedItem);
      return;
    }

    AppAudioService.instance.playSfx(SfxType.whoosh);
    final initialIdx = SpinWheelController.sliceIndexAtAngle(
      currentAngle,
      items.length,
    );
    _spinningItems = items;
    _spinHapticsEnabled = _isHapticsEnabled();
    _spinReduceMotion = MediaQuery.disableAnimationsOf(context);
    _currentSliceIndexNotifier.value = initialIdx;
    setState(() {
      _isSpinning = true;
      _startAngle = currentAngle;
      _targetAngle = plan.targetAngle;
      _lastTickIndex = initialIdx;
    });

    _spinController.forward(from: 0.0).then((_) {
      if (!mounted) return;
      AppAudioService.instance.playSfx(SfxType.victory);
      if (_spinHapticsEnabled) {
        HapticFeedback.mediumImpact();
      }
      _wheelAngleNotifier.value = _targetAngle;
      _pointerWobbleNotifier.value = 0.0;
      _currentSliceIndexNotifier.value = plan.targetIndex;
      setState(() {
        _isSpinning = false;
        _lastResult = landedItem;
      });
      _showResultDialog(landedItem);
    });
  }

  Future<void> _showResultDialog(SpinWheelItem item) async {
    final c = context.clay;
    final spinAgain = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.all(ClaySpace.s20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: ClaySurface(
              color: c.surface,
              shadowColor: ClayColors.lavenderDeep,
              radius: ClayRadius.lg,
              padding: const EdgeInsets.all(ClaySpace.s20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(
                    child: ClaySphere(
                      diameter: 56,
                      color: ClayColors.lavenderDeep,
                      icon: Icons.donut_large_rounded,
                      iconColor: ClayColors.white,
                      iconSize: 28,
                      hasHaloRing: true,
                    ),
                  ),
                  const SizedBox(height: ClaySpace.s16),
                  Center(
                    child: ClayBadge(
                      text: SpinWheelStrings.resultBadge,
                      backgroundColor: ClayColors.lavenderLight,
                      textColor: c.ink,
                    ),
                  ),
                  const SizedBox(height: ClaySpace.s10),
                  Text(
                    SpinWheelStrings.resultDialogTitle,
                    style: ClayText.caption.copyWith(color: c.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s6),
                  Text(
                    item.text,
                    style: ClayText.headline.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s20),
                  Row(
                    children: [
                      Expanded(
                        child: ClayPressable(
                          onTap: () => Navigator.of(dialogContext).pop(false),
                          semanticLabel: SpinWheelStrings.closeButton,
                          builder: (context, pressed) => ClaySurface(
                            color: c.well,
                            radius: ClayRadius.md,
                            pressed: pressed,
                            padding: const EdgeInsets.symmetric(
                              vertical: ClaySpace.s12,
                            ),
                            child: Center(
                              child: Text(
                                SpinWheelStrings.closeButton,
                                style: ClayText.button.copyWith(color: c.ink),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: ClaySpace.s12),
                      Expanded(
                        child: ClayPressable(
                          onTap: () => Navigator.of(dialogContext).pop(true),
                          semanticLabel: SpinWheelStrings.spinAgainButton,
                          builder: (context, pressed) => ClaySurface(
                            color: ClayColors.primary,
                            shadowColor: ClayColors.amberDeep,
                            radius: ClayRadius.md,
                            pressed: pressed,
                            padding: const EdgeInsets.symmetric(
                              vertical: ClaySpace.s12,
                            ),
                            child: Center(
                              child: Text(
                                SpinWheelStrings.spinAgainButton,
                                style: ClayText.button.copyWith(
                                  color: ClayColors.navy,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (spinAgain == true && mounted) {
      _startSpin();
    }
  }

  Future<void> _openEditor() async {
    if (_isSpinning) return;
    await Navigator.of(context).pushNamed(AppRoutes.spinwheelEditor);
    if (!mounted) return;
    setState(() {
      _lastResult = null;
    });
  }

  void _showPresetPickerSheet() {
    if (_isSpinning) return;
    final c = context.clay;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Consumer<SpinWheelController>(
          builder: (context, controller, _) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(ClaySpace.s16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: ClaySize.maxContentWidth,
                  ),
                  child: ClaySurface(
                    color: c.surface,
                    shadowColor: ClayColors.lavenderDeep,
                    radius: ClayRadius.lg,
                    padding: const EdgeInsets.all(ClaySpace.s20),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              const ClaySphere(
                                diameter: 36,
                                color: ClayColors.lavenderDeep,
                                icon: Icons.donut_large_rounded,
                                iconColor: ClayColors.white,
                                iconSize: 18,
                              ),
                              const SizedBox(width: ClaySpace.s12),
                              Expanded(
                                child: Text(
                                  SpinWheelStrings.presetSheetTitle,
                                  style: ClayText.title.copyWith(color: c.ink),
                                ),
                              ),
                              ClayPressable(
                                onTap: () => Navigator.of(sheetContext).pop(),
                                semanticLabel: SpinWheelStrings.closeButton,
                                builder: (context, pressed) => ClaySurface(
                                  color: c.well,
                                  isCircle: true,
                                  pressed: pressed,
                                  width: 40,
                                  height: 40,
                                  child: Center(
                                    child: ExcludeSemantics(
                                      child: Icon(
                                        Icons.close_rounded,
                                        size: 20,
                                        color: c.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: ClaySpace.s16),
                          Text(
                            SpinWheelStrings.presetSectionLabel.toUpperCase(),
                            style: ClayText.label.copyWith(
                              color: c.ink.withValues(alpha: 0.75),
                            ),
                          ),
                          const SizedBox(height: ClaySpace.s10),
                          for (var i = 0; i < controller.presets.length; i++) ...[
                            if (i > 0) const SizedBox(height: ClaySpace.s10),
                            _SourceOptionTile(
                              title: controller.presets[i].title,
                              subtitle: controller.presets[i].subtitle,
                              count: controller.presets[i].items.length,
                              isSelected:
                                  controller.source == SpinWheelSource.preset &&
                                  controller.selectedPresetId ==
                                      controller.presets[i].id,
                              onTap: () {
                                controller.selectPreset(
                                  controller.presets[i].id,
                                );
                                setState(() => _lastResult = null);
                                Navigator.of(sheetContext).pop();
                              },
                            ),
                          ],
                          const SizedBox(height: ClaySpace.s16),
                          Text(
                            SpinWheelStrings.customSectionLabel.toUpperCase(),
                            style: ClayText.label.copyWith(
                              color: c.ink.withValues(alpha: 0.75),
                            ),
                          ),
                          const SizedBox(height: ClaySpace.s10),
                          _SourceOptionTile(
                            title: SpinWheelStrings.customModeTitle,
                            subtitle: SpinWheelStrings.customModeSubtitle,
                            count: controller.customItems.length,
                            isSelected:
                                controller.source == SpinWheelSource.custom,
                            onTap: () {
                              controller.selectCustomMode();
                              setState(() => _lastResult = null);
                              Navigator.of(sheetContext).pop();
                            },
                          ),
                          const SizedBox(height: ClaySpace.s14),
                          ClayButton(
                            label: SpinWheelStrings.editCustomButton,
                            icon: Icons.edit_rounded,
                            variant: ClayButtonVariant.secondary,
                            onTap: () {
                              Navigator.of(sheetContext).pop();
                              _openEditor();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final controller = context.watch<SpinWheelController>();
    final items = controller.activeItems;
    final String statusBadge;
    final String staticHeadline;
    if (_isSpinning && items.isNotEmpty) {
      statusBadge = SpinWheelStrings.spinningBadge;
      staticHeadline = items[0].text;
    } else if (_lastResult != null) {
      statusBadge = SpinWheelStrings.resultBadge;
      staticHeadline = _lastResult!.text;
    } else if (!controller.canSpin) {
      statusBadge = SpinWheelStrings.customModeTitle;
      staticHeadline = SpinWheelStrings.needMoreItemsHint;
    } else {
      statusBadge = SpinWheelStrings.readyBadge;
      staticHeadline = SpinWheelStrings.readyPrompt;
    }

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ClaySize.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Bagian atas: Header, Pemilih Paket, Kartu Status, Tombol Putar
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ClaySpace.s20,
                    ClaySpace.s16,
                    ClaySpace.s20,
                    ClaySpace.s10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      EntranceAnimation(
                        index: 0,
                        child: Row(
                          children: [
                            ClayPressable(
                              onTap: () => Navigator.of(context).pop(),
                              semanticLabel:
                                  SpinWheelStrings.backButtonSemanticLabel,
                              builder: (context, pressed) => ClaySurface(
                                color: c.surface,
                                radius: ClayRadius.sm,
                                pressed: pressed,
                                width: ClaySize.minTouch,
                                height: ClaySize.minTouch,
                                child: Center(
                                  child: ExcludeSemantics(
                                    child: Icon(
                                      Icons.arrow_back_rounded,
                                      size: 22,
                                      color: c.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: ClaySpace.s12),
                            Expanded(
                              child: Text(
                                SpinWheelStrings.title,
                                style: ClayText.headline.copyWith(color: c.ink),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: ClaySpace.s12),
                            ClayPressable(
                              onTap: _openEditor,
                              semanticLabel:
                                  SpinWheelStrings.editWheelSemanticLabel,
                              builder: (context, pressed) => ClaySurface(
                                color: ClayColors.lavenderLight,
                                gradient: ClayColors.spinWheelGradient,
                                shadowColor: ClayColors.lavenderDeep,
                                radius: ClayRadius.sm,
                                pressed: pressed,
                                width: ClaySize.minTouch,
                                height: ClaySize.minTouch,
                                child: Center(
                                  child: ExcludeSemantics(
                                    child: Icon(
                                      Icons.tune_rounded,
                                      size: 22,
                                      color: c.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: ClaySpace.s14),
                      EntranceAnimation(
                        index: 1,
                        child: ClayPressable(
                          onTap: _showPresetPickerSheet,
                          semanticLabel:
                              SpinWheelStrings.choosePresetSemanticLabel,
                          builder: (context, pressed) => ClaySurface(
                            color: ClayColors.lavenderLight,
                            gradient: ClayColors.spinWheelGradient,
                            shadowColor: ClayColors.lavenderDeep,
                            radius: ClayRadius.pill,
                            pressed: pressed,
                            padding: const EdgeInsets.symmetric(
                              horizontal: ClaySpace.s14,
                              vertical: ClaySpace.s10,
                            ),
                            child: Row(
                              children: [
                                ExcludeSemantics(
                                  child: Icon(
                                    controller.source == SpinWheelSource.custom
                                        ? Icons.edit_rounded
                                        : Icons.auto_awesome_rounded,
                                    size: 18,
                                    color: ClayColors.lavenderDeep,
                                  ),
                                ),
                                const SizedBox(width: ClaySpace.s8),
                                Expanded(
                                  flex: 3,
                                  child: Text(
                                    controller.activeSourceTitle,
                                    style: ClayText.cardTitleSm.copyWith(
                                      color: c.ink,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: ClaySpace.s8),
                                Flexible(
                                  flex: 2,
                                  child: ClayBadge(
                                    text: SpinWheelStrings.itemCountBadge(
                                      items.length,
                                    ),
                                    backgroundColor: ClayColors.white
                                        .withValues(alpha: 0.78),
                                    textColor: c.ink,
                                    excludeSemantics: true,
                                  ),
                                ),
                                const SizedBox(width: ClaySpace.s4),
                                ExcludeSemantics(
                                  child: Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 20,
                                    color: c.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: ClaySpace.s12),
                      EntranceAnimation(
                        index: 2,
                        child: ClaySurface(
                          color: c.surface,
                          radius: ClayRadius.md,
                          padding: const EdgeInsets.symmetric(
                            horizontal: ClaySpace.s16,
                            vertical: ClaySpace.s12,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ClayBadge(
                                text: statusBadge,
                                backgroundColor: ClayColors.lavenderLight,
                                textColor: c.ink,
                              ),
                              const SizedBox(height: ClaySpace.s8),
                              // Tinggi tetap untuk 2 baris agar pergantian teks 1 <-> 2 baris
                              // saat berputar tidak mengubah ukuran Expanded(ClaySpinWheel).
                              RepaintBoundary(
                                child: SizedBox(
                                  height:
                                      MediaQuery.textScalerOf(context).scale(16) *
                                          1.3 *
                                          2 +
                                      4,
                                  child: Center(
                                    child: ValueListenableBuilder<int>(
                                      valueListenable:
                                          _currentSliceIndexNotifier,
                                      builder: (context, sliceIdx, _) {
                                        final headline =
                                            (_isSpinning && items.isNotEmpty)
                                            ? items[sliceIdx % items.length]
                                                  .text
                                            : staticHeadline;
                                        return Text(
                                          headline,
                                          style: ClayText.cardTitle.copyWith(
                                            color: c.ink,
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: ClaySpace.s12),
                      EntranceAnimation(
                        index: 3,
                        child: controller.canSpin
                            ? ClayButton(
                                label: _isSpinning
                                    ? SpinWheelStrings.spinningLabel
                                    : SpinWheelStrings.spinButtonLabel,
                                icon: Icons.play_arrow_rounded,
                                enabled: !_isSpinning,
                                onTap: _startSpin,
                              )
                            : ClayButton(
                                label: SpinWheelStrings.editCustomButton,
                                icon: Icons.add_rounded,
                                onTap: _openEditor,
                              ),
                      ),
                    ],
                  ),
                ),

                // Bagian bawah: Roda putar besar terpotong rapi di tepi bawah
                Expanded(
                  child: ClaySpinWheel(
                    items: items,
                    angleListenable: _wheelAngleNotifier,
                    isSpinning: _isSpinning,
                    canSpin: controller.canSpin,
                    pointerWobbleListenable: _pointerWobbleNotifier,
                    onSpinTap: _startSpin,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SourceOptionTile extends StatelessWidget {
  const _SourceOptionTile({
    required this.title,
    required this.subtitle,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClayPressable(
      onTap: onTap,
      semanticLabel: SpinWheelStrings.selectPresetSemanticLabel(title, count),
      builder: (context, pressed) => ClaySurface(
        color: isSelected ? ClayColors.lavenderLight : c.well,
        gradient: isSelected ? ClayColors.spinWheelGradient : null,
        shadowColor: isSelected ? ClayColors.lavenderDeep : null,
        radius: ClayRadius.md,
        pressed: pressed,
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpace.s14,
          vertical: ClaySpace.s12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        flex: 3,
                        child: Text(
                          title,
                          style: ClayText.cardTitleSm.copyWith(color: c.ink),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: ClaySpace.s8),
                      Flexible(
                        flex: 2,
                        child: ClayBadge(
                          text: SpinWheelStrings.itemCountBadge(count),
                          backgroundColor: ClayColors.white.withValues(
                            alpha: 0.78,
                          ),
                          textColor: c.ink,
                          excludeSemantics: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: ClaySpace.s4),
                  Text(
                    subtitle,
                    style: ClayText.caption.copyWith(color: c.secondaryText),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (isSelected) ...[
              const SizedBox(width: ClaySpace.s8),
              const ExcludeSemantics(
                child: Icon(
                  Icons.check_circle_rounded,
                  color: ClayColors.lavenderDeep,
                  size: 22,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
