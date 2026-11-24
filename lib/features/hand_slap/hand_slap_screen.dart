import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/strings/app_strings.dart';
import '../../core/strings/impostor_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_badge.dart';
import '../../widgets/clay/clay_button.dart';
import '../../widgets/clay/clay_pressable.dart';
import '../../widgets/clay/clay_sphere.dart';
import '../../widgets/clay/clay_surface.dart';
import '../../widgets/clay/clay_switch.dart';
import '../../widgets/clay/entrance_animation.dart';
import '../home/section_heading.dart';
import '../impostor/widgets/impostor_scaffold.dart';
import 'controllers/hand_slap_controller.dart';
import 'hand_slap_game_screen.dart';
import 'hand_slap_punishment.dart';
import 'widgets/hand_slap_guide_drawer.dart';

class HandSlapScreen extends StatefulWidget {
  const HandSlapScreen({super.key});

  @override
  State<HandSlapScreen> createState() => _HandSlapScreenState();
}

class _HandSlapScreenState extends State<HandSlapScreen> {
  static const List<int> _playerOptions = [2, 3, 4];
  static const List<int> _targetScoreOptions = [5, 7, 10];

  int _playerMode = 2;
  int _targetScore = 5;
  bool _isPunishmentActive = false;
  PunishmentType _punishmentType = PunishmentType.tod;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HandSlapController>().setPunishmentActive(false);
    });
  }

  Future<void> _startGame() async {
    context.read<HandSlapController>().setPunishmentActive(_isPunishmentActive);
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HandSlapGameScreen(
          playerMode: _playerMode,
          targetScore: _targetScore,
          punishmentType: _punishmentType,
        ),
      ),
    );
    if (!mounted) return;
    setState(() {
      _isPunishmentActive = false;
    });
    context.read<HandSlapController>().setPunishmentActive(false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ImpostorScaffold(
      title: AppStrings.handSlap,
      subtitle: 'Atur pemain, target poin & hukuman',
      endDrawer: const HandSlapGuideDrawer(),
      trailingAction: Builder(
        builder: (scaffoldContext) => ClayPressable(
          onTap: () => Scaffold.of(scaffoldContext).openEndDrawer(),
          semanticLabel: ImpostorStrings.gameMenuTooltip,
          builder: (context, pressed) => ClaySurface(
            color: ClayColors.white,
            shadowColor: ClayColors.coralDeep,
            radius: ClayRadius.sm,
            pressed: pressed,
            width: ClaySize.minTouch,
            height: ClaySize.minTouch,
            child: Center(
              child: ExcludeSemantics(
                child: Icon(Icons.menu_rounded, size: 22, color: c.ink),
              ),
            ),
          ),
        ),
      ),
      children: [
        EntranceAnimation(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Jumlah pemain'),
              const SizedBox(height: ClaySpace.s10),
              _SegmentedOptionRow<int>(
                options: _playerOptions,
                selectedValue: _playerMode,
                labelBuilder: (count) => '$count Pemain',
                semanticBuilder: (count) => 'Pilih $count pemain',
                onSelected: (value) {
                  setState(() => _playerMode = value);
                },
              ),
              const SizedBox(height: ClaySpace.s20),
              const SectionLabel('Target poin'),
              const SizedBox(height: ClaySpace.s10),
              _SegmentedOptionRow<int>(
                options: _targetScoreOptions,
                selectedValue: _targetScore,
                labelBuilder: (points) => '$points Poin',
                semanticBuilder: (points) => 'Target $points poin',
                onSelected: (value) {
                  setState(() => _targetScore = value);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        EntranceAnimation(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(ImpostorStrings.challengeSectionTitle),
              const SizedBox(height: ClaySpace.s10),
              _PunishmentChallengeSection(
                isActive: _isPunishmentActive,
                selectedType: _punishmentType,
                onActiveChanged: (value) {
                  setState(() => _isPunishmentActive = value);
                },
                onTypeSelected: (type) {
                  setState(() => _punishmentType = type);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        EntranceAnimation(
          index: 2,
          child: ClayButton(
            label: 'Mulai',
            icon: Icons.play_arrow_rounded,
            onTap: _startGame,
          ),
        ),
      ],
    );
  }
}

class _SegmentedOptionRow<T> extends StatelessWidget {
  const _SegmentedOptionRow({
    required this.options,
    required this.selectedValue,
    required this.labelBuilder,
    required this.semanticBuilder,
    required this.onSelected,
  });

  final List<T> options;
  final T selectedValue;
  final String Function(T value) labelBuilder;
  final String Function(T value) semanticBuilder;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Container(
      padding: const EdgeInsets.all(ClaySpace.s4),
      decoration: BoxDecoration(
        color: c.well,
        borderRadius: BorderRadius.circular(ClayRadius.md),
      ),
      child: Row(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(width: ClaySpace.s8),
            Expanded(
              child: _SegmentPillOption(
                label: labelBuilder(options[i]),
                semanticLabel: semanticBuilder(options[i]),
                selected: selectedValue == options[i],
                onTap: () => onSelected(options[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SegmentPillOption extends StatelessWidget {
  const _SegmentPillOption({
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
        builder: (context, pressed) => ClaySurface(
          color: selected ? ClayColors.primary : c.surface,
          shadowColor: selected ? ClayColors.amberDeep : null,
          radius: ClayRadius.sm,
          pressed: pressed,
          padding: const EdgeInsets.symmetric(
            horizontal: ClaySpace.s10,
            vertical: ClaySpace.s12,
          ),
          child: Center(
            child: Text(
              label,
              style: ClayText.button.copyWith(
                color: selected ? ClayColors.navy : c.secondaryText,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class _PunishmentChallengeSection extends StatelessWidget {
  const _PunishmentChallengeSection({
    required this.isActive,
    required this.selectedType,
    required this.onActiveChanged,
    required this.onTypeSelected,
  });

  final bool isActive;
  final PunishmentType selectedType;
  final ValueChanged<bool> onActiveChanged;
  final ValueChanged<PunishmentType> onTypeSelected;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: ClaySurface(
            color: c.surface,
            radius: ClayRadius.md,
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s16,
              vertical: ClaySpace.s12,
            ),
            child: Row(
              children: [
                const ExcludeSemantics(
                  child: ClaySphere(
                    diameter: 40,
                    color: ClayColors.lavenderDeep,
                    icon: Icons.emoji_events_rounded,
                    iconSize: 20,
                  ),
                ),
                const SizedBox(width: ClaySpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ImpostorStrings.enableChallengeLabel,
                        style: ClayText.cardTitleSm.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: ClaySpace.s4),
                      Text(
                        ImpostorStrings.enableChallengeSubtitle,
                        style: ClayText.caption.copyWith(
                          color: c.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: ClaySpace.s8),
                ClaySwitch(value: isActive, onChanged: onActiveChanged),
              ],
            ),
          ),
        ),
        if (isActive) ...[
          const SizedBox(height: ClaySpace.s14),
          Text(
            ImpostorStrings.selectChallengeTypeLabel,
            style: ClayText.caption.copyWith(color: c.secondaryText),
          ),
          const SizedBox(height: ClaySpace.s10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(child: _DisabledSpinWheelCard()),
              const SizedBox(width: ClaySpace.s14),
              Expanded(
                child: _SelectableTodCard(
                  selected: selectedType == PunishmentType.tod,
                  onTap: () => onTypeSelected(PunishmentType.tod),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _DisabledSpinWheelCard extends StatelessWidget {
  const _DisabledSpinWheelCard();

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Semantics(
      enabled: false,
      label:
          '${AppStrings.spinWheel}, ${AppStrings.spinWheelSubtitle}, ${AppStrings.comingSoon}',
      excludeSemantics: true,
      child: Opacity(
        opacity: 0.65,
        child: ClaySurface(
          color: c.well,
          radius: ClayRadius.md,
          padding: const EdgeInsets.all(ClaySpace.s14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClaySphere(
                diameter: 44,
                color: c.secondaryText,
                icon: Icons.donut_large_rounded,
                iconColor: ClayColors.white,
                iconSize: 22,
              ),
              const SizedBox(height: ClaySpace.s10),
              Text(
                AppStrings.spinWheel,
                style: ClayText.cardTitleSm.copyWith(color: c.secondaryText),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: ClaySpace.s4),
              Text(
                AppStrings.spinWheelSubtitle,
                style: ClayText.caption.copyWith(color: c.secondaryText),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: ClaySpace.s8),
              ClayBadge(
                text: AppStrings.comingSoon,
                backgroundColor: ClayColors.white,
                textColor: c.secondaryText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectableTodCard extends StatelessWidget {
  const _SelectableTodCard({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Semantics(
      selected: selected,
      child: ClayPressable(
        onTap: onTap,
        semanticLabel:
            '${AppStrings.truthOrDare}, ${AppStrings.truthOrDareSubtitle}',
        builder: (context, pressed) => Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ClayRadius.md),
            border: Border.all(
              color: selected ? ClayColors.navy : Colors.transparent,
              width: ClaySize.border,
            ),
          ),
          child: ClaySurface(
            color: selected ? ClayColors.violetDeep : c.surface,
            gradient: selected ? ClayColors.todGradient : null,
            shadowColor: selected ? ClayColors.violetDeep : null,
            radius: ClayRadius.md,
            pressed: pressed,
            padding: const EdgeInsets.all(ClaySpace.s14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 24),
                    const ClaySphere(
                      diameter: 44,
                      color: ClayColors.violetDeep,
                      icon: Icons.style_rounded,
                      iconColor: ClayColors.white,
                      iconSize: 22,
                    ),
                    if (selected)
                      Container(
                        width: 24,
                        height: 24,
                        decoration: const BoxDecoration(
                          color: ClayColors.navy,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 16,
                          color: ClayColors.white,
                        ),
                      )
                    else
                      const SizedBox(width: 24),
                  ],
                ),
                const SizedBox(height: ClaySpace.s10),
                Text(
                  AppStrings.truthOrDare,
                  style: ClayText.cardTitleSm.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: ClaySpace.s4),
                Text(
                  AppStrings.truthOrDareSubtitle,
                  style: ClayText.caption.copyWith(color: c.ink),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
