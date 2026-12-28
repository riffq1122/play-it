import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/strings/app_strings.dart';
import '../../../core/strings/barricade_strings.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../../impostor/widgets/challenge_selector.dart';
import '../../impostor/widgets/impostor_scaffold.dart';
import '../../impostor/widgets/player_name_field.dart';
import '../models/barricade_models.dart';
import '../providers/barricade_controller.dart';
import '../widgets/barricade_guide_drawer.dart';
import 'barricade_game_screen.dart';

class BarricadeScreen extends StatefulWidget {
  const BarricadeScreen({
    super.key,
    this.controller,
  });

  final BarricadeController? controller;

  @override
  State<BarricadeScreen> createState() => _BarricadeScreenState();
}

class _BarricadeScreenState extends State<BarricadeScreen> {
  static const List<int> _playerCountOptions = [2, 3, 4];

  BarricadeController get _effectiveController =>
      widget.controller ?? BarricadeController.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _effectiveController.resetSetupDefaults();
    });
  }

  void _startGame(
    BuildContext context,
    BarricadeController controller,
  ) {
    if (controller.duplicateNameIndexes.isNotEmpty) return;
    final isPunishmentEnabled = controller.challengesEnabled;
    final punishmentType = controller.punishmentType;
    controller.startGame();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BarricadeGameScreen(
          controller: controller,
          isPunishmentEnabled: isPunishmentEnabled,
          punishmentType: punishmentType,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BarricadeController>.value(
      value: _effectiveController,
      child: Consumer<BarricadeController>(
        builder: (context, controller, _) {
          final c = context.clay;
          final activeNames = controller.activePlayerNames;
          final duplicates = controller.duplicateNameIndexes;

          return ImpostorScaffold(
            title: AppStrings.barricade,
            subtitle: BarricadeStrings.setupSubtitle,
            endDrawer: const BarricadeGuideDrawer(),
            trailingAction: Builder(
              builder: (scaffoldContext) => ClayPressable(
                onTap: () => Scaffold.of(scaffoldContext).openEndDrawer(),
                semanticLabel: ImpostorStrings.gameMenuTooltip,
                builder: (context, pressed) => ClaySurface(
                  color: ClayColors.white,
                  shadowColor: ClayColors.mintDeep,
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
              // 1. Pilihan Jumlah Pemain (2, 3, atau 4 Pemain; default 2)
              EntranceAnimation(
                index: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(ImpostorStrings.playerCountLabel),
                    const SizedBox(height: ClaySpace.s10),
                    _PlayerCountSelectorRow(
                      options: _playerCountOptions,
                      selectedCount: controller.playerCount,
                      onSelected: controller.setPlayerCount,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ClaySpace.s20),

              // 2. Daftar Input Nama Pemain
              EntranceAnimation(
                index: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(ImpostorStrings.playerNamesLabel),
                    const SizedBox(height: ClaySpace.s10),
                    for (var i = 0; i < activeNames.length; i++) ...[
                      if (i > 0) const SizedBox(height: ClaySpace.s10),
                      PlayerNameField(
                        index: i,
                        value: activeNames[i],
                        hasDuplicateError: duplicates.contains(i),
                        onChanged: (value) =>
                            controller.updatePlayerName(i, value),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: ClaySpace.s20),

              // 3. Tantangan Hukuman (default OFF / false, tipe default PunishmentType.tod)
              EntranceAnimation(
                index: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(ImpostorStrings.challengeSectionTitle),
                    const SizedBox(height: ClaySpace.s10),
                    ChallengeSelector(
                      enabled: controller.challengesEnabled,
                      onEnabledChanged: controller.setChallengesEnabled,
                      selectedType: controller.punishmentType ==
                              BarricadePunishmentType.spinWheel
                          ? ChallengeType.spinWheel
                          : ChallengeType.tod,
                      onTypeChanged: (type) {
                        controller.setPunishmentType(
                          type == ChallengeType.spinWheel
                              ? BarricadePunishmentType.spinWheel
                              : BarricadePunishmentType.tod,
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ClaySpace.s20),

              // 4. Tombol Mulai Game
              EntranceAnimation(
                index: 3,
                child: ClayButton(
                  label: ImpostorStrings.startGame,
                  icon: Icons.play_arrow_rounded,
                  enabled: duplicates.isEmpty,
                  onTap: () => _startGame(context, controller),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PlayerCountSelectorRow extends StatelessWidget {
  const _PlayerCountSelectorRow({
    required this.options,
    required this.selectedCount,
    required this.onSelected,
  });

  final List<int> options;
  final int selectedCount;
  final ValueChanged<int> onSelected;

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
              child: _PlayerCountPillOption(
                count: options[i],
                selected: selectedCount == options[i],
                onTap: () => onSelected(options[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlayerCountPillOption extends StatelessWidget {
  const _PlayerCountPillOption({
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final label = BarricadeStrings.playerCountOption(count);

    return Semantics(
      selected: selected,
      child: ClayPressable(
        onTap: onTap,
        semanticLabel: BarricadeStrings.selectPlayerCountSemantic(label),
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
