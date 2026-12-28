import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/strings/impostor_strings.dart';
import '../../../core/strings/tod_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../../impostor/widgets/impostor_scaffold.dart';
import '../models/tod_card.dart';
import '../providers/tod_bank_controller.dart';
import '../widgets/tod_playing_card.dart';

class TodBankScreen extends StatefulWidget {
  const TodBankScreen({super.key});

  @override
  State<TodBankScreen> createState() => _TodBankScreenState();
}

class _TodBankScreenState extends State<TodBankScreen> {
  final TextEditingController _textController = TextEditingController();
  TodType _selectedType = TodType.truth;
  TodDifficulty _newCardDifficulty = TodDifficulty.medium;
  TodDifficulty? _selectedPackFilter;
  String? _feedbackMessage;
  bool _isError = false;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _submitNewCard(TodBankController controller) async {
    final error = await controller.addPrompt(
      _selectedType,
      _textController.text,
      difficulty: _newCardDifficulty,
    );
    if (!mounted) return;

    if (error != null) {
      setState(() {
        _feedbackMessage = error;
        _isError = true;
      });
      return;
    }

    _textController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _feedbackMessage = TodStrings.cardAddedSuccess;
      _isError = false;
    });
  }

  Future<void> _confirmAndDelete(
    BuildContext context,
    TodBankController bank,
    TodPrompt prompt,
  ) async {
    final c = context.clay;
    final confirmed = await showDialog<bool>(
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
                  Text(
                    TodStrings.deleteCardConfirmTitle,
                    style: ClayText.title.copyWith(color: c.ink),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s10),
                  Text(
                    prompt.text,
                    style: ClayText.caption.copyWith(color: c.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: ClaySpace.s20),
                  Row(
                    children: [
                      Expanded(
                        child: ClayPressable(
                          onTap: () => Navigator.of(dialogContext).pop(false),
                          semanticLabel: ImpostorStrings.cancel,
                          builder: (context, pressed) => ClaySurface(
                            color: c.well,
                            radius: ClayRadius.md,
                            pressed: pressed,
                            padding: const EdgeInsets.symmetric(
                              vertical: ClaySpace.s12,
                            ),
                            child: Center(
                              child: Text(
                                ImpostorStrings.cancel,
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
                          semanticLabel: TodStrings.deleteCardButton,
                          builder: (context, pressed) => ClaySurface(
                            color: ClayColors.coralDeep,
                            shadowColor: ClayColors.coralDeep,
                            radius: ClayRadius.md,
                            pressed: pressed,
                            padding: const EdgeInsets.symmetric(
                              vertical: ClaySpace.s12,
                            ),
                            child: Center(
                              child: Text(
                                TodStrings.deleteCardButton,
                                style: ClayText.button.copyWith(
                                  color: ClayColors.white,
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

    if (confirmed == true && mounted) {
      await bank.removeCustomPrompt(prompt);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final bank = context.watch<TodBankController>();
    final customList = bank.customPrompts;
    final defaultList = bank.defaultPrompts;

    return ImpostorScaffold(
      title: TodStrings.bankTitle,
      subtitle: TodStrings.bankDescription,
      children: [
        EntranceAnimation(
          index: 0,
          child: ClaySurface(
            color: c.surface,
            radius: ClayRadius.lg,
            padding: const EdgeInsets.all(ClaySpace.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  TodStrings.addCardHeader,
                  style: ClayText.cardTitle.copyWith(color: c.ink),
                ),
                const SizedBox(height: ClaySpace.s12),
                Text(
                  TodStrings.selectCategoryLabel,
                  style: ClayText.caption.copyWith(color: c.secondaryText),
                ),
                const SizedBox(height: ClaySpace.s8),
                Row(
                  children: [
                    Expanded(
                      child: _TypeSelectorChip(
                        label: TodStrings.truthLabel,
                        selected: _selectedType == TodType.truth,
                        palette: TodCardPalette.truth,
                        onTap: () => setState(() => _selectedType = TodType.truth),
                      ),
                    ),
                    const SizedBox(width: ClaySpace.s12),
                    Expanded(
                      child: _TypeSelectorChip(
                        label: TodStrings.dareLabel,
                        selected: _selectedType == TodType.dare,
                        palette: TodCardPalette.dare,
                        onTap: () => setState(() => _selectedType = TodType.dare),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ClaySpace.s12),
                Text(
                  TodStrings.difficultyLabel,
                  style: ClayText.caption.copyWith(color: c.secondaryText),
                ),
                const SizedBox(height: ClaySpace.s8),
                Row(
                  children: [
                    Expanded(
                      child: _FilterChip(
                        label: TodStrings.difficultyEasy,
                        selected: _newCardDifficulty == TodDifficulty.easy,
                        onTap: () => setState(
                          () => _newCardDifficulty = TodDifficulty.easy,
                        ),
                      ),
                    ),
                    const SizedBox(width: ClaySpace.s8),
                    Expanded(
                      child: _FilterChip(
                        label: TodStrings.difficultyMedium,
                        selected: _newCardDifficulty == TodDifficulty.medium,
                        onTap: () => setState(
                          () => _newCardDifficulty = TodDifficulty.medium,
                        ),
                      ),
                    ),
                    const SizedBox(width: ClaySpace.s8),
                    Expanded(
                      child: _FilterChip(
                        label: TodStrings.difficultyHard,
                        selected: _newCardDifficulty == TodDifficulty.hard,
                        onTap: () => setState(
                          () => _newCardDifficulty = TodDifficulty.hard,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: ClaySpace.s12),
                ClaySurface(
                  color: ClayColors.white,
                  radius: ClayRadius.md,
                  padding: const EdgeInsets.symmetric(
                    horizontal: ClaySpace.s14,
                    vertical: ClaySpace.s8,
                  ),
                  child: TextField(
                    controller: _textController,
                    maxLines: 3,
                    minLines: 2,
                    style: ClayText.cardTitleSm.copyWith(color: c.ink),
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submitNewCard(bank),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: _selectedType == TodType.truth
                          ? TodStrings.promptInputHintTruth
                          : TodStrings.promptInputHintDare,
                      hintStyle: ClayText.caption.copyWith(color: c.secondaryText),
                      border: InputBorder.none,
                    ),
                  ),
                ),
                if (_feedbackMessage != null) ...[
                  const SizedBox(height: ClaySpace.s10),
                  Text(
                    _feedbackMessage!,
                    style: ClayText.caption.copyWith(
                      color: _isError ? ClayColors.coralDeep : ClayColors.mintDeep,
                    ),
                  ),
                ],
                const SizedBox(height: ClaySpace.s14),
                ClayButton(
                  label: TodStrings.addCardButton,
                  icon: Icons.add_rounded,
                  onTap: () => _submitNewCard(bank),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        _PromptSection(
          index: 1,
          title: TodStrings.customCardsHeader,
          badgeBg: ClayColors.violetLight,
          prompts: customList,
          emptyText: TodStrings.emptyCustomCards,
          onDelete: (p) => _confirmAndDelete(context, bank, p),
        ),
        const SizedBox(height: ClaySpace.s20),
        _PromptSection(
          index: 2,
          title: TodStrings.defaultCardsHeader,
          badgeBg: c.well,
          prompts: _selectedPackFilter == null
              ? defaultList
              : defaultList
                  .where((p) => p.difficulty == _selectedPackFilter)
                  .toList(),
          packFilter: _selectedPackFilter,
          onPackFilterChanged: (filter) =>
              setState(() => _selectedPackFilter = filter),
        ),
      ],
    );
  }
}

class _PromptSection extends StatelessWidget {
  const _PromptSection({
    required this.index,
    required this.title,
    required this.badgeBg,
    required this.prompts,
    this.emptyText,
    this.onDelete,
    this.packFilter,
    this.onPackFilterChanged,
  });

  final int index;
  final String title;
  final Color badgeBg;
  final List<TodPrompt> prompts;
  final String? emptyText;
  final ValueChanged<TodPrompt>? onDelete;
  final TodDifficulty? packFilter;
  final ValueChanged<TodDifficulty?>? onPackFilterChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return EntranceAnimation(
      index: index,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: SectionTitle(title)),
              const SizedBox(width: ClaySpace.s8),
              ClayBadge(
                text: TodStrings.cardCountBadge(prompts.length),
                backgroundColor: badgeBg,
                textColor: c.ink,
              ),
            ],
          ),
          if (onPackFilterChanged != null) ...[
            const SizedBox(height: ClaySpace.s10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: [
                  _FilterChip(
                    label: TodStrings.allDifficulties,
                    selected: packFilter == null,
                    onTap: () => onPackFilterChanged!(null),
                  ),
                  const SizedBox(width: ClaySpace.s8),
                  _FilterChip(
                    label: TodStrings.packEasyTitle,
                    selected: packFilter == TodDifficulty.easy,
                    onTap: () => onPackFilterChanged!(TodDifficulty.easy),
                  ),
                  const SizedBox(width: ClaySpace.s8),
                  _FilterChip(
                    label: TodStrings.packMediumTitle,
                    selected: packFilter == TodDifficulty.medium,
                    onTap: () => onPackFilterChanged!(TodDifficulty.medium),
                  ),
                  const SizedBox(width: ClaySpace.s8),
                  _FilterChip(
                    label: TodStrings.packHardTitle,
                    selected: packFilter == TodDifficulty.hard,
                    onTap: () => onPackFilterChanged!(TodDifficulty.hard),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: ClaySpace.s10),
          if (prompts.isEmpty && emptyText != null)
            ClaySurface(
              color: c.well,
              radius: ClayRadius.md,
              padding: const EdgeInsets.all(ClaySpace.s16),
              child: Text(
                emptyText!,
                style: ClayText.caption.copyWith(color: c.secondaryText),
                textAlign: TextAlign.center,
              ),
            )
          else
            for (var i = 0; i < prompts.length; i++) ...[
              if (i > 0) const SizedBox(height: ClaySpace.s10),
              _TodPromptTile(
                prompt: prompts[i],
                onDelete: onDelete != null
                    ? () => onDelete!(prompts[i])
                    : null,
              ),
            ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClayPressable(
      onTap: onTap,
      builder: (context, pressed) => ClaySurface(
        color: selected ? ClayColors.violetLight : c.well,
        shadowColor: selected ? ClayColors.violetDeep : null,
        radius: ClayRadius.md,
        pressed: pressed,
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpace.s12,
          vertical: ClaySpace.s8,
        ),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ClayText.caption.copyWith(
              color: selected ? ClayColors.violetDeep : c.ink,
              fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _TypeSelectorChip extends StatelessWidget {
  const _TypeSelectorChip({
    required this.label,
    required this.selected,
    required this.palette,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final TodCardPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClayPressable(
      onTap: onTap,
      semanticLabel: TodStrings.categoryOptionSemanticLabel(label, selected),
      builder: (context, pressed) => ClaySurface(
        color: selected ? palette.coverOuter : c.well,
        shadowColor: selected ? palette.darkAccent : null,
        radius: ClayRadius.md,
        pressed: pressed,
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpace.s10,
          vertical: ClaySpace.s12,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected) ...[
              const ExcludeSemantics(
                child: Icon(
                  Icons.check_rounded,
                  size: 18,
                  color: ClayColors.white,
                ),
              ),
              const SizedBox(width: ClaySpace.s6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ClayText.cardTitleSm.copyWith(
                  color: selected ? ClayColors.white : c.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodPromptTile extends StatelessWidget {
  const _TodPromptTile({required this.prompt, this.onDelete});

  final TodPrompt prompt;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final isTruth = prompt.type == TodType.truth;
    final palette = TodCardPalette.of(prompt.type);
    final typeLabel = isTruth ? TodStrings.truthLabel : TodStrings.dareLabel;

    return RepaintBoundary(
      child: ClaySurface(
        color: c.surface,
        radius: ClayRadius.md,
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpace.s14,
          vertical: ClaySpace.s12,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ClayBadge(
              text: typeLabel,
              backgroundColor: palette.coverOuter.withValues(alpha: 0.20),
              textColor: palette.darkAccent,
            ),
            const SizedBox(width: ClaySpace.s10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    prompt.text,
                    style: ClayText.caption.copyWith(color: c.ink),
                  ),
                  const SizedBox(height: ClaySpace.s4),
                  Text(
                    prompt.difficulty.label,
                    style: ClayText.caption.copyWith(
                      color: c.secondaryText,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            if (onDelete != null) ...[
              const SizedBox(width: ClaySpace.s8),
              ClayPressable(
                onTap: onDelete!,
                semanticLabel: TodStrings.deleteCardSemanticLabel(
                  typeLabel,
                  prompt.text,
                ),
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
          ],
        ),
      ),
    );
  }
}


