import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/services/app_audio_service.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../core/strings/spin_wheel_strings.dart';
import '../../../core/strings/tod_strings.dart';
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
import '../widgets/spin_wheel_preset_sheet.dart';

enum _ResultDialogAction { proceed, spinAgain }

/// Layar hukuman Spin Wheel terpadu yang mendukung giliran 1..N pemain kalah
/// untuk dipakai bersama oleh Impostor, Hand Slap, Barricade, dan Ludo.
class SpinWheelPunishmentScreen extends StatefulWidget {
  const SpinWheelPunishmentScreen({
    super.key,
    required this.loserNames,
    this.subtitle,
    this.onBack,
    this.completedBuilder,
  });

  final List<String> loserNames;
  final String? subtitle;
  final VoidCallback? onBack;
  final WidgetBuilder? completedBuilder;

  @override
  State<SpinWheelPunishmentScreen> createState() =>
      _SpinWheelPunishmentScreenState();
}

class _SpinWheelPunishmentScreenState extends State<SpinWheelPunishmentScreen>
    with TickerProviderStateMixin {
  static const _spinDuration = Duration(milliseconds: 3000);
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
  int _lastHapticMs = 0;
  SpinWheelItem? _lastResult;
  List<SpinWheelItem> _spinningItems = const [];
  bool _spinHapticsEnabled = true;
  bool _spinReduceMotion = false;

  int _currentTurnIndex = 0;
  bool _isResultDialogOpen = false;
  bool _allCompleted = false;
  bool _handledEmptyPop = false;

  bool get _isLastPlayer => _currentTurnIndex >= widget.loserNames.length - 1;

  String get _currentPlayerName {
    if (widget.loserNames.isEmpty) return '';
    final idx = _currentTurnIndex.clamp(0, widget.loserNames.length - 1);
    return widget.loserNames[idx];
  }

  @override
  void initState() {
    super.initState();
    _spinController.addListener(_onSpinTick);
    _wobbleController.addListener(() {
      if (!mounted) return;
      final t = _wobbleController.value;
      _pointerWobbleNotifier.value =
          -0.18 * (1.0 - t) * (t < 0.5 ? (t * 2) : ((1 - t) * 2));
    });

    if (widget.loserNames.isEmpty && widget.completedBuilder == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _handledEmptyPop) return;
        _handledEmptyPop = true;
        Navigator.of(context).pop(true);
      });
    }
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
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      if (nowMs - _lastHapticMs >= 55) {
        _lastHapticMs = nowMs;
        if (_spinHapticsEnabled) {
          HapticFeedback.selectionClick();
        }
        if (!_spinReduceMotion) {
          _wobbleController.forward(from: 0.0);
        }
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
    final activePlayer = _currentPlayerName;

    if (MediaQuery.disableAnimationsOf(context)) {
      AppAudioService.instance.playSfx(SfxType.victory);
      _wheelAngleNotifier.value = plan.targetAngle;
      _currentSliceIndexNotifier.value = plan.targetIndex;
      setState(() {
        _lastResult = landedItem;
        _isSpinning = false;
      });
      _showResultDialog(landedItem, activePlayer);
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
      _showResultDialog(landedItem, activePlayer);
    });
  }

  Future<void> _showResultDialog(
    SpinWheelItem item,
    String playerName,
  ) async {
    final c = context.clay;
    setState(() => _isResultDialogOpen = true);
    _ResultDialogAction? action;
    try {
      action = await showDialog<_ResultDialogAction>(
        context: context,
        builder: (dialogContext) {
          final proceedLabel = _isLastPlayer
              ? TodStrings.finishChallengesButton
              : TodStrings.nextLoserButton;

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
                    if (playerName.isNotEmpty) ...[
                      Center(
                        child: ClayBadge(
                          text: playerName,
                          backgroundColor: ClayColors.lavenderLight,
                          textColor: c.ink,
                        ),
                      ),
                      const SizedBox(height: ClaySpace.s10),
                    ],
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
                    ClayButton(
                      label: proceedLabel,
                      icon: Icons.check_circle_rounded,
                      onTap: () => Navigator.of(
                        dialogContext,
                      ).pop(_ResultDialogAction.proceed),
                    ),
                    const SizedBox(height: ClaySpace.s12),
                    ClayButton(
                      label: SpinWheelStrings.spinAgainButton,
                      icon: Icons.replay_rounded,
                      variant: ClayButtonVariant.secondary,
                      onTap: () => Navigator.of(
                        dialogContext,
                      ).pop(_ResultDialogAction.spinAgain),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    } finally {
      if (mounted) {
        setState(() => _isResultDialogOpen = false);
      }
    }

    if (!mounted) return;
    if (action == _ResultDialogAction.proceed) {
      _nextTurnOrFinish();
    } else if (action == _ResultDialogAction.spinAgain) {
      _startSpin();
    }
  }

  void _nextTurnOrFinish() {
    if (_isLastPlayer) {
      if (widget.completedBuilder != null) {
        setState(() {
          _allCompleted = true;
          _lastResult = null;
        });
      } else {
        Navigator.of(context).pop(true);
      }
      return;
    }

    setState(() {
      _currentTurnIndex += 1;
      _lastResult = null;
    });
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
    showSpinWheelPresetPickerSheet(
      context: context,
      onSourceChanged: () {
        if (!mounted) return;
        setState(() => _lastResult = null);
      },
      onOpenEditor: _openEditor,
    );
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    if ((widget.loserNames.isEmpty || _allCompleted) &&
        widget.completedBuilder != null) {
      return widget.completedBuilder!(context);
    }

    if (widget.loserNames.isEmpty) {
      return Scaffold(backgroundColor: c.background);
    }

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
      staticHeadline = SpinWheelStrings.punishmentReadyPrompt;
    }

    final hasMultipleLosers = widget.loserNames.length > 1;
    final showProceedButton =
        _lastResult != null && !_isSpinning && !_isResultDialogOpen;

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
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ClaySpace.s20,
                    ClaySpace.s12,
                    ClaySpace.s20,
                    ClaySpace.s8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      EntranceAnimation(
                        index: 0,
                        child: Row(
                          children: [
                            ClayPressable(
                              onTap: _handleBack,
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
                      const SizedBox(height: ClaySpace.s10),
                      EntranceAnimation(
                        index: 1,
                        child: ClaySurface(
                          color: ClayColors.lavenderLight,
                          gradient: ClayColors.spinWheelGradient,
                          shadowColor: ClayColors.lavenderDeep,
                          radius: ClayRadius.md,
                          padding: const EdgeInsets.symmetric(
                            horizontal: ClaySpace.s14,
                            vertical: ClaySpace.s10,
                          ),
                          child: Row(
                            children: [
                              const ExcludeSemantics(
                                child: ClaySphere(
                                  diameter: 38,
                                  color: ClayColors.lavenderDeep,
                                  icon: Icons.person_rounded,
                                  iconSize: 20,
                                ),
                              ),
                              const SizedBox(width: ClaySpace.s12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: ClaySpace.s8,
                                      runSpacing: ClaySpace.s4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          ImpostorStrings.turnOf(
                                            _currentPlayerName,
                                          ),
                                          style: ClayText.cardTitleSm.copyWith(
                                            color: c.ink,
                                          ),
                                        ),
                                        if (hasMultipleLosers)
                                          ClayBadge(
                                            text: ImpostorStrings
                                                .challengeTurnProgress(
                                              _currentTurnIndex + 1,
                                              widget.loserNames.length,
                                            ),
                                            backgroundColor: ClayColors.white,
                                            textColor: c.ink,
                                          ),
                                      ],
                                    ),
                                    if (widget.subtitle != null) ...[
                                      const SizedBox(height: ClaySpace.s4),
                                      Text(
                                        widget.subtitle!,
                                        style: ClayText.caption.copyWith(
                                          color: c.ink,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: ClaySpace.s10),
                      EntranceAnimation(
                        index: 2,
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
                              vertical: ClaySpace.s8,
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
                      const SizedBox(height: ClaySpace.s10),
                      EntranceAnimation(
                        index: 3,
                        child: ClaySurface(
                          color: c.surface,
                          radius: ClayRadius.md,
                          padding: const EdgeInsets.symmetric(
                            horizontal: ClaySpace.s16,
                            vertical: ClaySpace.s10,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              ClayBadge(
                                text: statusBadge,
                                backgroundColor: ClayColors.lavenderLight,
                                textColor: c.ink,
                              ),
                              const SizedBox(height: ClaySpace.s6),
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
                      const SizedBox(height: ClaySpace.s10),
                      EntranceAnimation(
                        index: 4,
                        child: !controller.canSpin
                            ? ClayButton(
                                label: SpinWheelStrings.editCustomButton,
                                icon: Icons.add_rounded,
                                onTap: _openEditor,
                              )
                            : showProceedButton
                            ? ClayButton(
                                label: _isLastPlayer
                                    ? TodStrings.finishChallengesButton
                                    : TodStrings.nextLoserButton,
                                icon: Icons.check_circle_rounded,
                                onTap: _nextTurnOrFinish,
                              )
                            : ClayButton(
                                label: _isSpinning
                                    ? SpinWheelStrings.spinningLabel
                                    : SpinWheelStrings.spinButtonLabel,
                                icon: Icons.play_arrow_rounded,
                                enabled: !_isSpinning,
                                onTap: _startSpin,
                              ),
                      ),
                    ],
                  ),
                ),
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
