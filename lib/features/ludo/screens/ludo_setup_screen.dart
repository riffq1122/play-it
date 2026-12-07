import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/strings/impostor_strings.dart';
import '../../../core/strings/ludo_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../../impostor/widgets/impostor_scaffold.dart';
import '../providers/ludo_controller.dart';
import '../widgets/ludo_challenge_selector.dart';
import '../widgets/ludo_guide_drawer.dart';
import '../widgets/ludo_player_name_field.dart';
import 'ludo_game_placeholder_screen.dart';

class LudoSetupScreen extends StatelessWidget {
  const LudoSetupScreen({super.key});

  void _startGame(BuildContext context, LudoController controller) {
    if (!controller.canStartGame) return;
    final config = controller.startSession();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => LudoGamePlaceholderScreen(config: config),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final controller = context.watch<LudoController>();
    final activeNames = controller.activePlayerNames;
    final activeColors = controller.activePlayerColors;
    final duplicates = controller.duplicateNameIndexes;

    return ImpostorScaffold(
      title: LudoStrings.title,
      subtitle: LudoStrings.setupSubtitle,
      endDrawer: const LudoGuideDrawer(),
      trailingAction: Builder(
        builder: (scaffoldContext) => ClayPressable(
          onTap: () => Scaffold.of(scaffoldContext).openEndDrawer(),
          semanticLabel: ImpostorStrings.gameMenuTooltip,
          builder: (context, pressed) => ClaySurface(
            color: ClayColors.white,
            shadowColor: ClayColors.skyDeep,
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
        // 1. Pilihan Jumlah Pemain (2, 3, atau 4 Pemain; default 2)
        EntranceAnimation(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(LudoStrings.playerCountLabel),
              const SizedBox(height: ClaySpace.s10),
              _LudoPlayerCountRow(
                options: LudoController.playerCountOptions,
                selectedCount: controller.playerCount,
                onSelected: controller.setPlayerCount,
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 2. Daftar Nama & Warna Pemain
        EntranceAnimation(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(LudoStrings.playerNamesLabel),
              const SizedBox(height: ClaySpace.s10),
              for (var i = 0; i < activeNames.length; i++) ...[
                if (i > 0) const SizedBox(height: ClaySpace.s10),
                LudoPlayerNameField(
                  index: i,
                  value: activeNames[i],
                  playerColor: activeColors[i],
                  hasDuplicateError: duplicates.contains(i),
                  isLast: i == activeNames.length - 1,
                  onChanged: (value) => controller.updatePlayerName(i, value),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 3. Pilihan Tantangan Hukuman (Aktif / Nonaktif + Spin Wheel / Truth or Dare)
        EntranceAnimation(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(LudoStrings.challengeSectionTitle),
              const SizedBox(height: ClaySpace.s10),
              LudoChallengeSelector(
                enabled: controller.challengesEnabled,
                selectedType: controller.challengeType,
                onEnabledChanged: controller.setChallengesEnabled,
                onTypeSelected: controller.setChallengeType,
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 4. Tombol Mulai Game
        EntranceAnimation(
          index: 3,
          child: ClayButton(
            label: LudoStrings.startGame,
            icon: Icons.play_arrow_rounded,
            enabled: controller.canStartGame,
            onTap: () => _startGame(context, controller),
          ),
        ),
      ],
    );
  }
}

class _LudoPlayerCountRow extends StatelessWidget {
  const _LudoPlayerCountRow({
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
              child: _LudoPlayerCountPill(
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

class _LudoPlayerCountPill extends StatelessWidget {
  const _LudoPlayerCountPill({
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
    final label = LudoStrings.playerCountOption(count);

    return Semantics(
      selected: selected,
      child: ClayPressable(
        onTap: onTap,
        semanticLabel: LudoStrings.playerCountSemanticLabel(count),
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
