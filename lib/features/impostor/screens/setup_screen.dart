import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../providers/impostor_game_controller.dart';
import '../providers/word_bank_controller.dart';
import '../widgets/challenge_selector.dart';
import '../widgets/impostor_scaffold.dart';
import '../widgets/player_count_stepper.dart';
import '../widgets/player_name_field.dart';
import '../widgets/role_mode_selector.dart';

class ImpostorSetupScreen extends StatelessWidget {
  const ImpostorSetupScreen({super.key});

  Future<void> _showRiskyCompositionDialog(
    BuildContext context,
    List<String> reasons,
  ) async {
    final c = context.clay;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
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
                  Center(
                    child: ClaySphere(
                      diameter: 56,
                      color: ClayColors.coralDeep,
                      icon: Icons.warning_amber_rounded,
                      iconSize: 28,
                      hasHaloRing: true,
                    ),
                  ),
                  const SizedBox(height: ClaySpace.s16),
                  Text(
                    ImpostorStrings.riskyCompositionDialogTitle,
                    style: ClayText.title.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s10),
                  for (var i = 0; i < reasons.length; i++) ...[
                    if (i > 0) const SizedBox(height: ClaySpace.s8),
                    Text(
                      reasons[i],
                      style: ClayText.caption.copyWith(color: c.ink),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: ClaySpace.s20),
                  ClayButton(
                    label: ImpostorStrings.changeCompositionButton,
                    variant: ClayButtonVariant.coral,
                    onTap: () => Navigator.of(dialogContext).pop(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _onPlayerCountChanged(
    BuildContext context,
    ImpostorGameController controller,
    int newCount,
  ) {
    final wasAdjusted = controller.setPlayerCount(newCount);
    if (wasAdjusted && context.mounted) {
      final c = context.clay;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: ClayColors.navy,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(ClayRadius.sm),
            ),
            content: Text(
              ImpostorStrings.compositionAdjustedSnackbar,
              style: ClayText.caption.copyWith(color: c.surface),
            ),
          ),
        );
    }
  }

  void _onWordBankModeTapped(
    BuildContext context,
    WordBankController wordBank,
    WordBankMode targetMode,
  ) {
    if ((targetMode == WordBankMode.customOnly ||
            targetMode == WordBankMode.mixed) &&
        wordBank.customPairs.isEmpty) {
      final c = context.clay;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: ClayColors.navy,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(ClayRadius.sm),
            ),
            content: Text(
              ImpostorStrings.emptyCustomWordsSnackbar,
              style: ClayText.caption.copyWith(color: c.surface),
            ),
          ),
        );
      return;
    }
    wordBank.setMode(targetMode);
  }

  void _startGame(BuildContext context) {
    final gameController = context.read<ImpostorGameController>();
    if (gameController.duplicateNameIndexes.isNotEmpty) return;

    if (gameController.isCompositionRisky) {
      _showRiskyCompositionDialog(context, gameController.compositionErrors);
      return;
    }

    final wordBank = context.read<WordBankController>();
    final pair = wordBank.randomPair();
    gameController.startGame(pair);
    Navigator.of(context).pushNamed(AppRoutes.impostorReveal);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final controller = context.watch<ImpostorGameController>();
    final wordBank = context.watch<WordBankController>();
    final activeNames = controller.activePlayerNames;
    final duplicates = controller.duplicateNameIndexes;
    final hasCustomWords = wordBank.customPairs.isNotEmpty;

    return ImpostorScaffold(
      title: ImpostorStrings.title,
      subtitle: ImpostorStrings.setupSubtitle,
      trailingAction: ClayPressable(
        onTap: () => Navigator.of(context).pushNamed(AppRoutes.wordBank),
        semanticLabel: ImpostorStrings.wordBankTooltip,
        builder: (context, pressed) => ClaySurface(
          color: ClayColors.white,
          shadowColor: ClayColors.coralDeep,
          radius: ClayRadius.sm,
          pressed: pressed,
          width: ClaySize.minTouch,
          height: ClaySize.minTouch,
          child: Center(
            child: ExcludeSemantics(
              child: Icon(
                Icons.menu_book_rounded,
                size: 22,
                color: c.ink,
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
              const SectionLabel(ImpostorStrings.playerCountLabel),
              const SizedBox(height: ClaySpace.s10),
              PlayerCountStepper(
                count: controller.playerCount,
                onChanged: (value) =>
                    _onPlayerCountChanged(context, controller, value),
              ),
              const SizedBox(height: ClaySpace.s20),
              const SectionLabel(ImpostorStrings.roleDistributionLabel),
              const SizedBox(height: ClaySpace.s10),
              RoleModeSelector(
                mode: controller.roleMode,
                roleCount: controller.roleCount,
                isRisky: controller.isCompositionRisky,
                riskyReasons: controller.compositionErrors,
                onModeChanged: controller.setRoleMode,
                onImpostorChanged: controller.setCustomImpostor,
                onMrWhiteChanged: controller.setCustomMrWhite,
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
              const SectionLabel(ImpostorStrings.playerNamesLabel),
              const SizedBox(height: ClaySpace.s10),
              for (var i = 0; i < activeNames.length; i++) ...[
                if (i > 0) const SizedBox(height: ClaySpace.s10),
                PlayerNameField(
                  index: i,
                  value: activeNames[i],
                  hasDuplicateError: duplicates.contains(i),
                  onChanged: (value) => controller.updatePlayerName(i, value),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        EntranceAnimation(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel(ImpostorStrings.wordBankSourceLabel),
              const SizedBox(height: ClaySpace.s10),
              _WordBankSourceSelector(
                selectedMode: wordBank.mode,
                hasCustomWords: hasCustomWords,
                onModeTapped: (mode) =>
                    _onWordBankModeTapped(context, wordBank, mode),
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        EntranceAnimation(
          index: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(ImpostorStrings.challengeSectionTitle),
              const SizedBox(height: ClaySpace.s10),
              ChallengeSelector(
                enabled: controller.challengesEnabled,
                onEnabledChanged: controller.setChallengesEnabled,
              ),
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        EntranceAnimation(
          index: 4,
          child: ClayButton(
            label: ImpostorStrings.startGame,
            icon: Icons.play_arrow_rounded,
            enabled: duplicates.isEmpty,
            onTap: () => _startGame(context),
          ),
        ),
      ],
    );
  }
}

class _WordBankSourceSelector extends StatelessWidget {
  const _WordBankSourceSelector({
    required this.selectedMode,
    required this.hasCustomWords,
    required this.onModeTapped,
  });

  final WordBankMode selectedMode;
  final bool hasCustomWords;
  final ValueChanged<WordBankMode> onModeTapped;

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
          Expanded(
            child: _WordSourceSegmentOption(
              label: ImpostorStrings.wordSourceDefault,
              semanticLabel: ImpostorStrings.wordSourceDefaultSemanticLabel,
              selected: selectedMode == WordBankMode.defaultOnly,
              visuallyDisabled: false,
              onTap: () => onModeTapped(WordBankMode.defaultOnly),
            ),
          ),
          const SizedBox(width: ClaySpace.s8),
          Expanded(
            child: _WordSourceSegmentOption(
              label: ImpostorStrings.wordSourceCustom,
              semanticLabel: ImpostorStrings.wordSourceCustomSemanticLabel,
              selected: selectedMode == WordBankMode.customOnly,
              visuallyDisabled: !hasCustomWords,
              onTap: () => onModeTapped(WordBankMode.customOnly),
            ),
          ),
          const SizedBox(width: ClaySpace.s8),
          Expanded(
            child: _WordSourceSegmentOption(
              label: ImpostorStrings.wordSourceMixed,
              semanticLabel: ImpostorStrings.wordSourceMixedSemanticLabel,
              selected: selectedMode == WordBankMode.mixed,
              visuallyDisabled: !hasCustomWords,
              onTap: () => onModeTapped(WordBankMode.mixed),
            ),
          ),
        ],
      ),
    );
  }
}

class _WordSourceSegmentOption extends StatelessWidget {
  const _WordSourceSegmentOption({
    required this.label,
    required this.semanticLabel,
    required this.selected,
    required this.visuallyDisabled,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final bool selected;
  final bool visuallyDisabled;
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
            return Opacity(
              opacity: visuallyDisabled ? 0.45 : 1.0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: ClaySize.minTouch),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: ClaySpace.s8,
                      vertical: ClaySpace.s10,
                    ),
                    child: Text(
                      label,
                      style: ClayText.button.copyWith(color: c.secondaryText),
                      textAlign: TextAlign.center,
                    ),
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
              horizontal: ClaySpace.s8,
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
