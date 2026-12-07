import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../core/strings/ludo_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../../impostor/widgets/challenge_selector.dart';
import '../../impostor/widgets/impostor_scaffold.dart';
import '../models/ludo_models.dart';
import '../providers/ludo_controller.dart';
import '../widgets/ludo_color_theme.dart';
import '../widgets/ludo_guide_drawer.dart';

class LudoSetupScreen extends StatelessWidget {
  const LudoSetupScreen({super.key});

  static const List<int> _playerCountOptions = [2, 3, 4];

  void _startGame(BuildContext context, LudoController controller) {
    if (!controller.canStartGame) return;
    final started = controller.startGame();
    if (started && context.mounted) {
      Navigator.of(context).pushNamed(AppRoutes.ludoPlay);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final controller = context.watch<LudoController>();
    final playerCount = controller.playerCount;
    final draftNames = controller.activeDraftNames;
    final colors = controller.assignedColors;
    final errors = controller.nameErrors;

    return ImpostorScaffold(
      title: LudoStrings.title,
      subtitle: LudoStrings.setupSubtitle,
      endDrawer: const LudoGuideDrawer(),
      trailingAction: Builder(
        builder: (scaffoldContext) => ClayPressable(
          onTap: () => Scaffold.of(scaffoldContext).openEndDrawer(),
          semanticLabel: LudoStrings.gameMenuTooltip,
          builder: (context, pressed) => ClaySurface(
            color: ClayColors.white,
            shadowColor: ClayColors.skyDeep,
            radius: ClayRadius.sm,
            pressed: pressed,
            width: ClaySize.minTouch,
            height: ClaySize.minTouch,
            child: Center(
              child: ExcludeSemantics(
                child: Icon(
                  Icons.menu_rounded,
                  size: 22,
                  color: c.ink,
                ),
              ),
            ),
          ),
        ),
      ),
      children: [
        // 1. Jumlah Pemain & Pilihan Warna 2 Pemain
        EntranceAnimation(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(LudoStrings.playerCountLabel),
              const SizedBox(height: ClaySpace.s10),
              _SegmentedRow<int>(
                options: _playerCountOptions,
                selectedValue: playerCount,
                labelBuilder: LudoStrings.playerCountOption,
                semanticBuilder: LudoStrings.playerCountSemantic,
                onSelected: controller.setPlayerCount,
              ),
              if (playerCount == 2) ...[
                const SizedBox(height: ClaySpace.s20),
                const SectionLabel(LudoStrings.colorPairLabel),
                const SizedBox(height: ClaySpace.s10),
                _SegmentedRow<TwoPlayerColorPair>(
                  options: TwoPlayerColorPair.values,
                  selectedValue: controller.twoPlayerColorPair,
                  labelBuilder: (pair) => pair == TwoPlayerColorPair.redYellow
                      ? LudoStrings.pairRedYellow
                      : LudoStrings.pairGreenBlue,
                  semanticBuilder: (pair) =>
                      pair == TwoPlayerColorPair.redYellow
                          ? LudoStrings.pairRedYellowSemantic
                          : LudoStrings.pairGreenBlueSemantic,
                  onSelected: controller.setTwoPlayerColorPair,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 2. Nama dan Warna Pemain (urutan main selalu sesuai warna)
        EntranceAnimation(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(LudoStrings.playerNamesLabel),
              const SizedBox(height: ClaySpace.s10),
              for (var i = 0; i < playerCount; i++) ...[
                if (i > 0) const SizedBox(height: ClaySpace.s10),
                _LudoPlayerNameField(
                  index: i,
                  value: draftNames[i],
                  color: colors[i],
                  errorText: errors[i],
                  onChanged: (value) => controller.updatePlayerName(i, value),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 3. Tantangan Hukuman (memakai ulang ChallengeSelector bersama)
        EntranceAnimation(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(ImpostorStrings.challengeSectionTitle),
              const SizedBox(height: ClaySpace.s10),
              ChallengeSelector(
                enabled: controller.challengesEnabled,
                onEnabledChanged: controller.setChallengesEnabled,
                selectedType: controller.challengeType,
                onTypeChanged: controller.setChallengeType,
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 4. Tombol Mulai Permainan
        EntranceAnimation(
          index: 3,
          child: ClayButton(
            label: LudoStrings.startGameButton,
            icon: Icons.play_arrow_rounded,
            enabled: controller.canStartGame,
            onTap: () => _startGame(context, controller),
          ),
        ),
      ],
    );
  }
}

class _SegmentedRow<T> extends StatelessWidget {
  const _SegmentedRow({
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
              child: _SegmentOption(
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

class _LudoPlayerNameField extends StatefulWidget {
  const _LudoPlayerNameField({
    required this.index,
    required this.value,
    required this.color,
    required this.errorText,
    required this.onChanged,
  });

  final int index;
  final String value;
  final LudoColor color;
  final String? errorText;
  final ValueChanged<String> onChanged;

  @override
  State<_LudoPlayerNameField> createState() => _LudoPlayerNameFieldState();
}

class _LudoPlayerNameFieldState extends State<_LudoPlayerNameField> {
  late final TextEditingController _textController;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _LudoPlayerNameField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _textController.text) {
      _textController.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final number = widget.index + 1;
    final hasError = widget.errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClaySurface(
          color: hasError ? ClayColors.coralLight : c.surface,
          shadowColor: hasError ? ClayColors.coralDeep : widget.color.deepAccent,
          radius: ClayRadius.md,
          padding: const EdgeInsets.symmetric(
            horizontal: ClaySpace.s12,
            vertical: ClaySpace.s8,
          ),
          child: Row(
            children: [
              // Pratinjau Warna + Kode Huruf Warna
              ExcludeSemantics(
                child: Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: widget.color.primaryColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: ClayColors.navy.withValues(alpha: 0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    widget.color.symbolPrefix,
                    style: ClayText.cardTitleSm.copyWith(
                      color: widget.color.onPrimaryTextColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: ClaySpace.s12),
              Expanded(
                child: TextField(
                  key: ValueKey('ludo_name_field_${widget.index}'),
                  controller: _textController,
                  onChanged: widget.onChanged,
                  style: ClayText.cardTitleSm.copyWith(color: c.ink),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: LudoStrings.playerNameFieldLabel(
                      number,
                      widget.color.label,
                    ),
                    labelStyle: ClayText.caption.copyWith(
                      color: c.secondaryText,
                    ),
                    hintText: LudoStrings.defaultPlayerName(number),
                    hintStyle: ClayText.caption.copyWith(
                      color: c.secondaryText,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: ClaySpace.s4,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: ClaySpace.s8),
              ClayBadge(
                text: widget.color.label,
                backgroundColor: widget.color.surfaceLight,
                textColor: c.ink,
                excludeSemantics: true,
              ),
            ],
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: ClaySpace.s4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ClaySpace.s12),
            child: Text(
              widget.errorText!,
              style: ClayText.caption.copyWith(color: c.ink),
            ),
          ),
        ],
      ],
    );
  }
}

