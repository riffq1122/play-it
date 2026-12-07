import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/strings/spin_wheel_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../models/spin_wheel_models.dart';
import '../providers/spin_wheel_controller.dart';

void showSpinWheelPresetPickerSheet({
  required BuildContext context,
  required VoidCallback onSourceChanged,
  required VoidCallback onOpenEditor,
}) {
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
                              onSourceChanged();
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
                            onSourceChanged();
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
                            onOpenEditor();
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
