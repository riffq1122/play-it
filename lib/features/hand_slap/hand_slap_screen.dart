import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/strings/app_strings.dart';
import '../../core/strings/hand_slap_strings.dart';
import '../../core/strings/impostor_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_button.dart';
import '../../widgets/clay/clay_pressable.dart';
import '../../widgets/clay/clay_surface.dart';
import '../../widgets/clay/entrance_animation.dart';
import '../home/section_heading.dart';
import '../impostor/widgets/challenge_selector.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = context.read<HandSlapController>();
      controller.setPunishmentActive(false);
      controller.setPunishmentType(PunishmentType.tod);
    });
  }

  void _startGame() {
    final controller = context.read<HandSlapController>();
    final isPunishmentActive = controller.isPunishmentActive;
    final punishmentType = controller.punishmentType;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HandSlapGameScreen(
          playerMode: _playerMode,
          targetScore: _targetScore,
          isPunishmentActive: isPunishmentActive,
          punishmentType: punishmentType,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final controller = context.watch<HandSlapController>();

    return ImpostorScaffold(
      title: AppStrings.handSlap,
      subtitle: HandSlapStrings.setupSubtitle,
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
              SectionLabel(HandSlapStrings.playerCountLabel),
              const SizedBox(height: ClaySpace.s10),
              _SegmentedOptionRow<int>(
                options: _playerOptions,
                selectedValue: _playerMode,
                labelBuilder: HandSlapStrings.playerCountOption,
                semanticBuilder: HandSlapStrings.selectPlayerCountSemantic,
                onSelected: (value) {
                  setState(() => _playerMode = value);
                },
              ),
              const SizedBox(height: ClaySpace.s20),
              SectionLabel(HandSlapStrings.targetPointsLabel),
              const SizedBox(height: ClaySpace.s10),
              _SegmentedOptionRow<int>(
                options: _targetScoreOptions,
                selectedValue: _targetScore,
                labelBuilder: HandSlapStrings.targetPointsOption,
                semanticBuilder: HandSlapStrings.targetPointsSemantic,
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
              SectionTitle(ImpostorStrings.challengeSectionTitle),
              const SizedBox(height: ClaySpace.s10),
              ChallengeSelector(
                enabled: controller.isPunishmentActive,
                onEnabledChanged: controller.setPunishmentActive,
                selectedType:
                    controller.punishmentType == PunishmentType.spinWheel
                    ? ChallengeType.spinWheel
                    : ChallengeType.tod,
                onTypeChanged: (type) {
                  controller.setPunishmentType(
                    type == ChallengeType.spinWheel
                        ? PunishmentType.spinWheel
                        : PunishmentType.tod,
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        EntranceAnimation(
          index: 2,
          child: ClayButton(
            label: HandSlapStrings.startButton,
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
