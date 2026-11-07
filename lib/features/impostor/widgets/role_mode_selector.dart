import 'package:flutter/material.dart';

import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../logic/role_distribution.dart';
import '../models/role.dart';

class RoleModeSelector extends StatelessWidget {
  const RoleModeSelector({
    super.key,
    required this.mode,
    required this.roleCount,
    required this.isRisky,
    required this.riskyReasons,
    required this.onModeChanged,
    required this.onImpostorChanged,
    required this.onMrWhiteChanged,
  });

  final RoleMode mode;
  final RoleCount roleCount;
  final bool isRisky;
  final List<String> riskyReasons;
  final ValueChanged<RoleMode> onModeChanged;
  final ValueChanged<int> onImpostorChanged;
  final ValueChanged<int> onMrWhiteChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final canIncrementCustom = roleCount.civilian > 0;
    final canDecrementImpostor = roleCount.impostor > 1;
    final canDecrementMrWhite = roleCount.mrWhite > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Segmented Toggle (Otomatis / Kustom)
        Container(
          padding: const EdgeInsets.all(ClaySpace.s4),
          decoration: BoxDecoration(
            color: c.well,
            borderRadius: BorderRadius.circular(ClayRadius.md),
          ),
          child: Row(
            children: [
              Expanded(
                child: _SegmentOption(
                  label: ImpostorStrings.modeAuto,
                  semanticLabel: ImpostorStrings.modeAutoSemanticLabel,
                  selected: mode == RoleMode.auto,
                  onTap: () => onModeChanged(RoleMode.auto),
                ),
              ),
              const SizedBox(width: ClaySpace.s8),
              Expanded(
                child: _SegmentOption(
                  label: ImpostorStrings.modeCustom,
                  semanticLabel: ImpostorStrings.modeCustomSemanticLabel,
                  selected: mode == RoleMode.custom,
                  onTap: () => onModeChanged(RoleMode.custom),
                ),
              ),
            ],
          ),
        ),

        // 2. Kontrol Kustom (hanya muncul saat mode Kustom)
        if (mode == RoleMode.custom) ...[
          const SizedBox(height: ClaySpace.s12),
          ClaySurface(
            color: c.surface,
            radius: ClayRadius.md,
            padding: const EdgeInsets.all(ClaySpace.s14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Civilian (read-only badge)
                _CivilianReadOnlyRow(count: roleCount.civilian),
                const SizedBox(height: ClaySpace.s12),
                // Impostor Stepper
                _CustomRoleStepperRow(
                  label: ImpostorStrings.roleImpostor,
                  icon: Icons.person_search_rounded,
                  sphereColor: ClayColors.coralDeep,
                  count: roleCount.impostor,
                  canDecrement: canDecrementImpostor,
                  canIncrement: canIncrementCustom,
                  decreaseSemanticLabel:
                      ImpostorStrings.decreaseImpostorSemanticLabel,
                  increaseSemanticLabel:
                      ImpostorStrings.increaseImpostorSemanticLabel,
                  onDecrement: () => onImpostorChanged(roleCount.impostor - 1),
                  onIncrement: () => onImpostorChanged(roleCount.impostor + 1),
                ),
                const SizedBox(height: ClaySpace.s12),
                // Mr. White Stepper
                _CustomRoleStepperRow(
                  label: ImpostorStrings.roleMrWhite,
                  icon: Icons.help_outline_rounded,
                  sphereColor: ClayColors.lavenderDeep,
                  count: roleCount.mrWhite,
                  canDecrement: canDecrementMrWhite,
                  canIncrement: canIncrementCustom,
                  decreaseSemanticLabel:
                      ImpostorStrings.decreaseMrWhiteSemanticLabel,
                  increaseSemanticLabel:
                      ImpostorStrings.increaseMrWhiteSemanticLabel,
                  onDecrement: () => onMrWhiteChanged(roleCount.mrWhite - 1),
                  onIncrement: () => onMrWhiteChanged(roleCount.mrWhite + 1),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: ClaySpace.s12),

        // 3. Ringkasan Komposisi Real-time (dengan indikator merah jika berisiko)
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ClayRadius.md),
            border: isRisky
                ? Border.all(
                    color: ClayColors.coralDeep,
                    width: ClaySize.border,
                  )
                : null,
          ),
          child: ClaySurface(
            color: isRisky ? ClayColors.coralLight : c.surface,
            gradient: isRisky ? ClayColors.impostorGradient : null,
            shadowColor: isRisky ? ClayColors.coralDeep : ClayColors.skyDeep,
            radius: ClayRadius.md,
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s14,
              vertical: ClaySpace.s12,
            ),
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      ExcludeSemantics(
                        child: Icon(
                          isRisky
                              ? Icons.error_outline_rounded
                              : Icons.groups_rounded,
                          size: 20,
                          color: c.ink,
                        ),
                      ),
                      const SizedBox(width: ClaySpace.s8),
                      Expanded(
                        child: Text(
                          ImpostorStrings.roleCompositionSummary(
                            total: roleCount.total,
                            civilian: roleCount.civilian,
                            impostor: roleCount.impostor,
                            mrWhite: roleCount.mrWhite,
                          ),
                          style: ClayText.cardTitleSm.copyWith(color: c.ink),
                        ),
                      ),
                    ],
                  ),
                  if (isRisky && riskyReasons.isNotEmpty) ...[
                    const SizedBox(height: ClaySpace.s4),
                    Text(
                      riskyReasons.first,
                      style: ClayText.caption.copyWith(color: c.ink),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),

        // 4. Peringatan 3 Pemain (tampil di kedua mode)
        if (roleCount.total == 3) ...[
          const SizedBox(height: ClaySpace.s10),
          ClaySurface(
            color: ClayColors.violetLight,
            gradient: ClayColors.todGradient,
            shadowColor: ClayColors.violetDeep,
            radius: ClayRadius.md,
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s14,
              vertical: ClaySpace.s10,
            ),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Icon(
                    Icons.warning_amber_rounded,
                    size: 20,
                    color: c.ink,
                  ),
                ),
                const SizedBox(width: ClaySpace.s8),
                Expanded(
                  child: Text(
                    ImpostorStrings.threePlayersWarning,
                    style: ClayText.caption.copyWith(color: c.ink),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SegmentOption extends StatelessWidget {
  const _SegmentOption({
    required this.label,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Semantics(
      selected: selected,
      child: ClayPressable(
        onTap: onTap,
        semanticLabel: semanticLabel,
        builder: (context, pressed) {
          if (!selected) {
            return ConstrainedBox(
              constraints: const BoxConstraints(minHeight: ClaySize.minTouch),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ClaySpace.s12,
                    vertical: ClaySpace.s10,
                  ),
                  child: Text(
                    label,
                    style: ClayText.button.copyWith(color: c.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }

          return ClaySurface(
            color: ClayColors.primary,
            shadowColor: ClayColors.amberDeep,
            radius: ClayRadius.sm,
            pressed: pressed,
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s12,
              vertical: ClaySpace.s10,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Center(
                child: Text(
                  label,
                  style: ClayText.button.copyWith(color: ClayColors.navy),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CivilianReadOnlyRow extends StatelessWidget {
  const _CivilianReadOnlyRow({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return MergeSemantics(
      child: Row(
        children: [
          ExcludeSemantics(
            child: ClaySphere(
              diameter: 36,
              color: ClayColors.mintDeep,
              icon: Icons.groups_rounded,
              iconSize: 18,
            ),
          ),
          const SizedBox(width: ClaySpace.s10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ImpostorStrings.roleCivilian,
                  style: ClayText.cardTitleSm.copyWith(color: c.ink),
                ),
                Text(
                  ImpostorStrings.autoCalculatedBadge,
                  style: ClayText.caption.copyWith(color: c.secondaryText),
                ),
              ],
            ),
          ),
          ClayBadge(
            text: '$count ${ImpostorStrings.roleCivilian}',
            backgroundColor: ClayColors.mintLight,
            textColor: c.ink,
          ),
        ],
      ),
    );
  }
}

class _CustomRoleStepperRow extends StatelessWidget {
  const _CustomRoleStepperRow({
    required this.label,
    required this.icon,
    required this.sphereColor,
    required this.count,
    required this.canDecrement,
    required this.canIncrement,
    required this.decreaseSemanticLabel,
    required this.increaseSemanticLabel,
    required this.onDecrement,
    required this.onIncrement,
  });

  final String label;
  final IconData icon;
  final Color sphereColor;
  final int count;
  final bool canDecrement;
  final bool canIncrement;
  final String decreaseSemanticLabel;
  final String increaseSemanticLabel;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Row(
      children: [
        ExcludeSemantics(
          child: ClaySphere(
            diameter: 36,
            color: sphereColor,
            icon: icon,
            iconSize: 18,
          ),
        ),
        const SizedBox(width: ClaySpace.s10),
        Expanded(
          child: Text(
            label,
            style: ClayText.cardTitleSm.copyWith(color: c.ink),
          ),
        ),
        _SmallStepButton(
          icon: Icons.remove_rounded,
          semanticLabel: decreaseSemanticLabel,
          enabled: canDecrement,
          onTap: onDecrement,
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$count',
            style: ClayText.cardTitle.copyWith(color: c.ink),
            textAlign: TextAlign.center,
          ),
        ),
        _SmallStepButton(
          icon: Icons.add_rounded,
          semanticLabel: increaseSemanticLabel,
          enabled: canIncrement,
          onTap: onIncrement,
        ),
      ],
    );
  }
}

class _SmallStepButton extends StatelessWidget {
  const _SmallStepButton({
    required this.icon,
    required this.semanticLabel,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    Widget buildSurface(bool pressed) {
      return ClaySurface(
        color: c.well,
        radius: ClayRadius.sm,
        pressed: pressed,
        width: ClaySize.minTouch,
        height: ClaySize.minTouch,
        child: Center(
          child: ExcludeSemantics(
            child: Icon(
              icon,
              size: 20,
              color: c.ink,
            ),
          ),
        ),
      );
    }

    if (!enabled) {
      return Semantics(
        button: true,
        enabled: false,
        label: semanticLabel,
        excludeSemantics: true,
        child: Opacity(
          opacity: 0.4,
          child: buildSurface(false),
        ),
      );
    }

    return ClayPressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      builder: (context, pressed) => buildSurface(pressed),
    );
  }
}

