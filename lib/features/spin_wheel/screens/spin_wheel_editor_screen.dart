import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/strings/spin_wheel_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../models/spin_wheel_models.dart';
import '../providers/spin_wheel_controller.dart';
import '../widgets/clay_spin_wheel.dart';

class SpinWheelEditorScreen extends StatefulWidget {
  const SpinWheelEditorScreen({super.key});

  @override
  State<SpinWheelEditorScreen> createState() => _SpinWheelEditorScreenState();
}

class _SpinWheelEditorScreenState extends State<SpinWheelEditorScreen> {
  final TextEditingController _inputController = TextEditingController();
  late SpinWheelSource _activeTab;
  String? _feedbackMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _activeTab = context.read<SpinWheelController>().source;
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  Future<void> _submitNewItem(SpinWheelController controller) async {
    final error = await controller.addCustomItem(_inputController.text);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _feedbackMessage = error;
        _isError = true;
      });
      return;
    }

    _inputController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _feedbackMessage = SpinWheelStrings.addedSuccess;
      _isError = false;
    });
  }

  Future<void> _showEditDialog(
    SpinWheelController controller,
    SpinWheelItem item,
  ) async {
    final c = context.clay;
    final editController = TextEditingController(text: item.text);
    String? dialogError;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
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
                      Text(
                        SpinWheelStrings.editChallengeDialogTitle,
                        style: ClayText.title.copyWith(color: c.ink),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: ClaySpace.s12),
                      ClaySurface(
                        color: c.well,
                        radius: ClayRadius.md,
                        padding: const EdgeInsets.symmetric(
                          horizontal: ClaySpace.s14,
                          vertical: ClaySpace.s8,
                        ),
                        child: TextField(
                          controller: editController,
                          maxLength: SpinWheelController.maxTextLength,
                          style: ClayText.cardTitleSm.copyWith(color: c.ink),
                          decoration: const InputDecoration(
                            isDense: true,
                            counterText: '',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      if (dialogError != null) ...[
                        const SizedBox(height: ClaySpace.s8),
                        Text(
                          dialogError!,
                          style: ClayText.caption.copyWith(
                            color: ClayColors.coralDeep,
                          ),
                        ),
                      ],
                      const SizedBox(height: ClaySpace.s16),
                      Row(
                        children: [
                          Expanded(
                            child: ClayPressable(
                              onTap: () => Navigator.of(dialogContext).pop(),
                              semanticLabel: SpinWheelStrings.cancelButton,
                              builder: (context, pressed) => ClaySurface(
                                color: c.well,
                                radius: ClayRadius.md,
                                pressed: pressed,
                                padding: const EdgeInsets.symmetric(
                                  vertical: ClaySpace.s12,
                                ),
                                child: Center(
                                  child: Text(
                                    SpinWheelStrings.cancelButton,
                                    style: ClayText.button.copyWith(
                                      color: c.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: ClaySpace.s12),
                          Expanded(
                            child: ClayPressable(
                              onTap: () async {
                                final error = await controller.updateCustomItem(
                                  item.id,
                                  editController.text,
                                );
                                if (error != null) {
                                  setDialogState(() => dialogError = error);
                                  return;
                                }
                                if (dialogContext.mounted) {
                                  Navigator.of(dialogContext).pop();
                                }
                                if (mounted) {
                                  setState(() {
                                    _feedbackMessage =
                                        SpinWheelStrings.updatedSuccess;
                                    _isError = false;
                                  });
                                }
                              },
                              semanticLabel: SpinWheelStrings.saveButton,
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
                                    SpinWheelStrings.saveButton,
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
      },
    );

    editController.dispose();
  }

  Future<void> _confirmClearCustom(SpinWheelController controller) async {
    final c = context.clay;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.all(ClaySpace.s20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: ClaySurface(
              color: c.surface,
              shadowColor: ClayColors.coralDeep,
              radius: ClayRadius.lg,
              padding: const EdgeInsets.all(ClaySpace.s20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    SpinWheelStrings.resetCustomConfirmTitle,
                    style: ClayText.title.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s8),
                  Text(
                    SpinWheelStrings.resetCustomConfirmMessage,
                    style: ClayText.caption.copyWith(color: c.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s20),
                  Row(
                    children: [
                      Expanded(
                        child: ClayPressable(
                          onTap: () => Navigator.of(dialogContext).pop(false),
                          semanticLabel: SpinWheelStrings.cancelButton,
                          builder: (context, pressed) => ClaySurface(
                            color: c.well,
                            radius: ClayRadius.md,
                            pressed: pressed,
                            padding: const EdgeInsets.symmetric(
                              vertical: ClaySpace.s12,
                            ),
                            child: Center(
                              child: Text(
                                SpinWheelStrings.cancelButton,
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
                          semanticLabel: SpinWheelStrings.deleteButton,
                          builder: (context, pressed) => ClaySurface(
                            color: ClayColors.coralLight,
                            gradient: ClayColors.impostorGradient,
                            shadowColor: ClayColors.coralDeep,
                            radius: ClayRadius.md,
                            pressed: pressed,
                            padding: const EdgeInsets.symmetric(
                              vertical: ClaySpace.s12,
                            ),
                            child: Center(
                              child: Text(
                                SpinWheelStrings.deleteButton,
                                style: ClayText.button.copyWith(color: c.ink),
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

    if (confirmed == true && mounted) {
      await controller.clearCustomItems();
      setState(() {
        _feedbackMessage = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final controller = context.watch<SpinWheelController>();

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ClaySize.maxContentWidth,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.all(ClaySpace.s20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  EntranceAnimation(
                    index: 0,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                SpinWheelStrings.editorTitle,
                                style: ClayText.headline.copyWith(color: c.ink),
                              ),
                              const SizedBox(height: ClaySpace.s4),
                              Text(
                                SpinWheelStrings.editorSubtitle,
                                style: ClayText.caption.copyWith(
                                  color: c.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: ClaySpace.s20),

                  // Toggle Mode: Paket Game vs Kustom
                  EntranceAnimation(
                    index: 1,
                    child: ClaySurface(
                      color: c.well,
                      radius: ClayRadius.md,
                      padding: const EdgeInsets.all(ClaySpace.s6),
                      child: Row(
                        children: [
                          Expanded(
                            child: _ModeTabButton(
                              label: SpinWheelStrings.modePresetTab,
                              icon: Icons.auto_awesome_rounded,
                              selected: _activeTab == SpinWheelSource.preset,
                              onTap: () => setState(
                                () => _activeTab = SpinWheelSource.preset,
                              ),
                            ),
                          ),
                          const SizedBox(width: ClaySpace.s8),
                          Expanded(
                            child: _ModeTabButton(
                              label: SpinWheelStrings.modeCustomTab,
                              icon: Icons.edit_rounded,
                              selected: _activeTab == SpinWheelSource.custom,
                              onTap: () => setState(
                                () => _activeTab = SpinWheelSource.custom,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: ClaySpace.s20),

                  if (_activeTab == SpinWheelSource.preset)
                    _buildPresetSection(context, controller)
                  else
                    _buildCustomSection(context, controller),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPresetSection(
    BuildContext context,
    SpinWheelController controller,
  ) {
    final c = context.clay;

    return EntranceAnimation(
      index: 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel(SpinWheelStrings.presetSectionLabel),
          const SizedBox(height: ClaySpace.s10),
          for (var i = 0; i < controller.presets.length; i++) ...[
            if (i > 0) const SizedBox(height: ClaySpace.s14),
            _PresetPackCard(
              preset: controller.presets[i],
              isActive:
                  controller.source == SpinWheelSource.preset &&
                  controller.selectedPresetId == controller.presets[i].id,
              onUsePreset: () {
                controller.selectPreset(controller.presets[i].id);
                Navigator.of(context).pop();
              },
              onCopyToCustom: () async {
                await controller.copyPresetToCustom(controller.presets[i].id);
                if (!mounted) return;
                setState(() {
                  _activeTab = SpinWheelSource.custom;
                  _feedbackMessage = SpinWheelStrings.copiedPresetFeedback;
                  _isError = false;
                });
              },
              inkColor: c.ink,
              secondaryTextColor: c.secondaryText,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCustomSection(
    BuildContext context,
    SpinWheelController controller,
  ) {
    final c = context.clay;
    final items = controller.customItems;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Form Tambah Tantangan
        EntranceAnimation(
          index: 2,
          child: ClaySurface(
            color: c.surface,
            radius: ClayRadius.lg,
            padding: const EdgeInsets.all(ClaySpace.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  SpinWheelStrings.addChallengeHeader,
                  style: ClayText.cardTitle.copyWith(color: c.ink),
                ),
                const SizedBox(height: ClaySpace.s12),
                ClaySurface(
                  color: c.well,
                  radius: ClayRadius.md,
                  padding: const EdgeInsets.symmetric(
                    horizontal: ClaySpace.s14,
                    vertical: ClaySpace.s8,
                  ),
                  child: TextField(
                    controller: _inputController,
                    maxLength: SpinWheelController.maxTextLength,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submitNewItem(controller),
                    style: ClayText.cardTitleSm.copyWith(color: c.ink),
                    decoration: InputDecoration(
                      isDense: true,
                      counterText: '',
                      hintText: SpinWheelStrings.addChallengeHint,
                      hintStyle: ClayText.caption.copyWith(
                        color: c.secondaryText,
                      ),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                if (_feedbackMessage != null) ...[
                  const SizedBox(height: ClaySpace.s10),
                  Text(
                    _feedbackMessage!,
                    style: ClayText.caption.copyWith(
                      color: _isError
                          ? ClayColors.coralDeep
                          : ClayColors.mintDeep,
                    ),
                  ),
                ],
                const SizedBox(height: ClaySpace.s14),
                ClayButton(
                  label: SpinWheelStrings.addChallengeButton,
                  icon: Icons.add_rounded,
                  onTap: () => _submitNewItem(controller),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // Salin Cepat dari Paket Game
        EntranceAnimation(
          index: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionTitle(SpinWheelStrings.copyFromPresetHeader),
              const SizedBox(height: ClaySpace.s10),
              Wrap(
                spacing: ClaySpace.s8,
                runSpacing: ClaySpace.s8,
                children: [
                  for (final preset in controller.presets)
                    ClayPressable(
                      onTap: () async {
                        await controller.copyPresetToCustom(preset.id);
                        if (!mounted) return;
                        setState(() {
                          _feedbackMessage =
                              SpinWheelStrings.copiedPresetFeedback;
                          _isError = false;
                        });
                      },
                      semanticLabel: preset.title,
                      builder: (context, pressed) => ClaySurface(
                        color: ClayColors.lavenderLight,
                        shadowColor: ClayColors.lavenderDeep,
                        radius: ClayRadius.pill,
                        pressed: pressed,
                        padding: const EdgeInsets.symmetric(
                          horizontal: ClaySpace.s14,
                          vertical: ClaySpace.s10,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const ExcludeSemantics(
                              child: Icon(
                                Icons.content_copy_rounded,
                                size: 15,
                                color: ClayColors.lavenderDeep,
                              ),
                            ),
                            const SizedBox(width: ClaySpace.s6),
                            Text(
                              preset.title,
                              style: ClayText.caption.copyWith(color: c.ink),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // Daftar Tantangan Kustom
        EntranceAnimation(
          index: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: SectionTitle(SpinWheelStrings.customListHeader),
                  ),
                  const SizedBox(width: ClaySpace.s8),
                  ClayBadge(
                    text: SpinWheelStrings.itemCountBadge(items.length),
                    backgroundColor: ClayColors.lavenderLight,
                    textColor: c.ink,
                  ),
                ],
              ),
              const SizedBox(height: ClaySpace.s10),
              if (items.isEmpty)
                ClaySurface(
                  color: c.well,
                  radius: ClayRadius.md,
                  padding: const EdgeInsets.all(ClaySpace.s16),
                  child: Text(
                    SpinWheelStrings.emptyCustomList,
                    style: ClayText.caption.copyWith(color: c.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                )
              else ...[
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: ClaySpace.s10),
                  _CustomItemTile(
                    index: i,
                    total: items.length,
                    item: items[i],
                    onEdit: () => _showEditDialog(controller, items[i]),
                    onDelete: () => controller.removeCustomItem(items[i].id),
                  ),
                ],
                const SizedBox(height: ClaySpace.s16),
                ClayButton(
                  label: SpinWheelStrings.useThisWheelButton,
                  icon: Icons.check_rounded,
                  enabled: items.length >= SpinWheelController.minItems,
                  onTap: () {
                    controller.selectCustomMode();
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: ClaySpace.s12),
                ClayButton(
                  label: SpinWheelStrings.resetCustomButton,
                  icon: Icons.delete_sweep_rounded,
                  variant: ClayButtonVariant.coral,
                  onTap: () => _confirmClearCustom(controller),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClayPressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, pressed) => ClaySurface(
        color: selected ? ClayColors.lavenderLight : Colors.transparent,
        gradient: selected ? ClayColors.spinWheelGradient : null,
        shadowColor: selected ? ClayColors.lavenderDeep : null,
        radius: ClayRadius.sm,
        pressed: pressed,
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpace.s12,
          vertical: ClaySpace.s12,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ExcludeSemantics(
              child: Icon(
                icon,
                size: 18,
                color: selected ? ClayColors.lavenderDeep : c.secondaryText,
              ),
            ),
            const SizedBox(width: ClaySpace.s6),
            Flexible(
              child: Text(
                label,
                style: ClayText.cardTitleSm.copyWith(
                  color: selected ? c.ink : c.secondaryText,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetPackCard extends StatelessWidget {
  const _PresetPackCard({
    required this.preset,
    required this.isActive,
    required this.onUsePreset,
    required this.onCopyToCustom,
    required this.inkColor,
    required this.secondaryTextColor,
  });

  final SpinWheelPreset preset;
  final bool isActive;
  final VoidCallback onUsePreset;
  final VoidCallback onCopyToCustom;
  final Color inkColor;
  final Color secondaryTextColor;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClaySurface(
      color: isActive ? ClayColors.lavenderLight : c.surface,
      gradient: isActive ? ClayColors.spinWheelGradient : null,
      shadowColor: isActive ? ClayColors.lavenderDeep : null,
      radius: ClayRadius.md,
      padding: const EdgeInsets.all(ClaySpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  preset.title,
                  style: ClayText.cardTitle.copyWith(color: inkColor),
                ),
              ),
              const SizedBox(width: ClaySpace.s8),
              ClayBadge(
                text: isActive
                    ? SpinWheelStrings.activePresetBadge
                    : SpinWheelStrings.itemCountBadge(preset.items.length),
                backgroundColor: isActive
                    ? ClayColors.white
                    : ClayColors.lavenderLight,
                textColor: inkColor,
              ),
            ],
          ),
          const SizedBox(height: ClaySpace.s6),
          Text(
            preset.subtitle,
            style: ClayText.caption.copyWith(color: secondaryTextColor),
          ),
          const SizedBox(height: ClaySpace.s12),
          Wrap(
            spacing: ClaySpace.s6,
            runSpacing: ClaySpace.s6,
            children: [
              for (final item in preset.items)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ClaySpace.s10,
                    vertical: ClaySpace.s4,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? ClayColors.white.withValues(alpha: 0.72)
                        : c.well,
                    borderRadius: BorderRadius.circular(ClayRadius.pill),
                  ),
                  child: Text(
                    item.text,
                    style: ClayText.caption.copyWith(color: inkColor),
                  ),
                ),
            ],
          ),
          const SizedBox(height: ClaySpace.s14),
          Row(
            children: [
              Expanded(
                child: ClayButton(
                  label: SpinWheelStrings.useThisWheelButton,
                  icon: Icons.check_rounded,
                  onTap: onUsePreset,
                ),
              ),
              const SizedBox(width: ClaySpace.s10),
              ClayPressable(
                onTap: onCopyToCustom,
                semanticLabel:
                    '${SpinWheelStrings.copyFromPresetHeader} ${preset.title}',
                builder: (context, pressed) => ClaySurface(
                  color: ClayColors.white,
                  shadowColor: ClayColors.lavenderDeep,
                  radius: ClayRadius.md,
                  pressed: pressed,
                  width: ClaySize.minTouch,
                  height: ClaySize.minTouch,
                  child: Center(
                    child: ExcludeSemantics(
                      child: Icon(
                        Icons.content_copy_rounded,
                        size: 20,
                        color: inkColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CustomItemTile extends StatelessWidget {
  const _CustomItemTile({
    required this.index,
    required this.total,
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final int index;
  final int total;
  final SpinWheelItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final palette = ClaySpinWheel.paletteForSlice(index, total);

    return ClaySurface(
      color: c.surface,
      radius: ClayRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: ClaySpace.s12,
        vertical: ClaySpace.s10,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: palette.light,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: ClayText.badge.copyWith(color: c.ink),
              ),
            ),
          ),
          const SizedBox(width: ClaySpace.s12),
          Expanded(
            child: Text(
              item.text,
              style: ClayText.cardTitleSm.copyWith(color: c.ink),
            ),
          ),
          const SizedBox(width: ClaySpace.s8),
          ClayPressable(
            onTap: onEdit,
            semanticLabel: SpinWheelStrings.editItemSemanticLabel(item.text),
            builder: (context, pressed) => ClaySurface(
              color: c.well,
              radius: ClayRadius.sm,
              pressed: pressed,
              width: ClaySize.minTouch,
              height: ClaySize.minTouch,
              child: Center(
                child: ExcludeSemantics(
                  child: Icon(Icons.edit_rounded, size: 19, color: c.ink),
                ),
              ),
            ),
          ),
          const SizedBox(width: ClaySpace.s8),
          ClayPressable(
            onTap: onDelete,
            semanticLabel: SpinWheelStrings.deleteItemSemanticLabel(item.text),
            builder: (context, pressed) => ClaySurface(
              color: ClayColors.coralLight,
              shadowColor: ClayColors.coralDeep,
              radius: ClayRadius.sm,
              pressed: pressed,
              width: ClaySize.minTouch,
              height: ClaySize.minTouch,
              child: Center(
                child: ExcludeSemantics(
                  child: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: c.ink,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
