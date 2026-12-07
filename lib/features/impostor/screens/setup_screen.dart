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
import 'word_bank_screen.dart';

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
    wordBank.setMode(targetMode);
    if (targetMode == WordBankMode.customOnly) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => const WordBankScreen(isTransientMode: true),
        ),
      );
    }
  }

  void _startGame(BuildContext context) {
    final gameController = context.read<ImpostorGameController>();
    if (gameController.duplicateNameIndexes.isNotEmpty) return;

    if (gameController.isCompositionRisky) {
      _showRiskyCompositionDialog(context, gameController.compositionErrors);
      return;
    }

    final wordBank = context.read<WordBankController>();
    if (wordBank.mode == WordBankMode.customOnly &&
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

    return ImpostorScaffold(
      title: ImpostorStrings.title,
      subtitle: ImpostorStrings.setupSubtitle,
      endDrawer: const _ImpostorGuideDrawer(),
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
                selectedType: controller.challengeType,
                onTypeChanged: controller.setChallengeType,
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
    required this.onModeTapped,
  });

  final WordBankMode selectedMode;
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
              onTap: () => onModeTapped(WordBankMode.defaultOnly),
            ),
          ),
          const SizedBox(width: ClaySpace.s8),
          Expanded(
            child: _WordSourceSegmentOption(
              label: ImpostorStrings.wordSourceCustom,
              semanticLabel: ImpostorStrings.wordSourceCustomSemanticLabel,
              selected: selectedMode == WordBankMode.customOnly,
              onTap: () => onModeTapped(WordBankMode.customOnly),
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

class _ImpostorGuideDrawer extends StatefulWidget {
  const _ImpostorGuideDrawer();

  @override
  State<_ImpostorGuideDrawer> createState() => _ImpostorGuideDrawerState();
}

class _ImpostorGuideDrawerState extends State<_ImpostorGuideDrawer> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final isHowToPlay = _selectedTabIndex == 0;
    final items = isHowToPlay
        ? ImpostorStrings.howToPlaySteps
        : ImpostorStrings.ruleItems;

    return Drawer(
      backgroundColor: c.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(ClaySpace.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const ExcludeSemantics(
                    child: ClaySphere(
                      diameter: 40,
                      color: ClayColors.coralDeep,
                      icon: Icons.menu_book_rounded,
                      iconColor: ClayColors.white,
                      iconSize: 20,
                    ),
                  ),
                  const SizedBox(width: ClaySpace.s12),
                  Expanded(
                    child: Text(
                      ImpostorStrings.guideHeaderTitle,
                      style: ClayText.title.copyWith(color: c.ink),
                    ),
                  ),
                  const SizedBox(width: ClaySpace.s8),
                  ClayPressable(
                    onTap: () => Navigator.of(context).pop(),
                    semanticLabel: ImpostorStrings.closeGuideTooltip,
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
                            Icons.close_rounded,
                            size: 22,
                            color: c.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: ClaySpace.s20),
              Container(
                padding: const EdgeInsets.all(ClaySpace.s4),
                decoration: BoxDecoration(
                  color: c.well,
                  borderRadius: BorderRadius.circular(ClayRadius.md),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _WordSourceSegmentOption(
                        label: ImpostorStrings.howToPlayTab,
                        semanticLabel:
                            ImpostorStrings.howToPlayTabSemanticLabel,
                        selected: isHowToPlay,
                        onTap: () => setState(() => _selectedTabIndex = 0),
                      ),
                    ),
                    const SizedBox(width: ClaySpace.s8),
                    Expanded(
                      child: _WordSourceSegmentOption(
                        label: ImpostorStrings.rulesTab,
                        semanticLabel: ImpostorStrings.rulesTabSemanticLabel,
                        selected: !isHowToPlay,
                        onTap: () => setState(() => _selectedTabIndex = 1),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ClaySpace.s16),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0) const SizedBox(height: ClaySpace.s10),
                        ClaySurface(
                          color: c.surface,
                          radius: ClayRadius.md,
                          padding: const EdgeInsets.all(ClaySpace.s12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClaySurface(
                                color: isHowToPlay
                                    ? ClayColors.skyLight
                                    : ClayColors.coralLight,
                                radius: ClayRadius.pill,
                                width: 28,
                                height: 28,
                                child: Center(
                                  child: isHowToPlay
                                      ? Text(
                                          '${i + 1}',
                                          style: ClayText.badge.copyWith(
                                            color: ClayColors.navy,
                                          ),
                                        )
                                      : const ExcludeSemantics(
                                          child: Icon(
                                            Icons.check_rounded,
                                            size: 16,
                                            color: ClayColors.navy,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(width: ClaySpace.s12),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: ClaySpace.s4,
                                  ),
                                  child: Text(
                                    items[i],
                                    style: ClayText.caption.copyWith(
                                      color: c.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
