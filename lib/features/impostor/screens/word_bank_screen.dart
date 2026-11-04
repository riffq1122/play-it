import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../models/word_pair.dart';
import '../providers/word_bank_controller.dart';
import '../widgets/impostor_scaffold.dart';

class WordBankScreen extends StatefulWidget {
  const WordBankScreen({super.key});

  @override
  State<WordBankScreen> createState() => _WordBankScreenState();
}

class _WordBankScreenState extends State<WordBankScreen> {
  final TextEditingController _firstController = TextEditingController();
  final TextEditingController _secondController = TextEditingController();
  String? _feedbackMessage;
  bool _isError = false;

  @override
  void dispose() {
    _firstController.dispose();
    _secondController.dispose();
    super.dispose();
  }

  Future<void> _submitNewPair(WordBankController controller) async {
    final error = await controller.addPair(
      _firstController.text,
      _secondController.text,
    );
    if (!mounted) return;

    if (error != null) {
      setState(() {
        _feedbackMessage = error;
        _isError = true;
      });
      return;
    }

    _firstController.clear();
    _secondController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _feedbackMessage = ImpostorStrings.wordAddedSuccess;
      _isError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final wordBank = context.watch<WordBankController>();
    final customPairs = wordBank.customPairs;
    final defaultPairs = wordBank.defaultPairs;

    return ImpostorScaffold(
      title: ImpostorStrings.wordBankTitle,
      subtitle: ImpostorStrings.wordBankDescription,
      children: [
        // 1. Form tambah pasangan kata
        EntranceAnimation(
          index: 0,
          child: ClaySurface(
            color: ClayColors.skyLight,
            gradient: ClayColors.ludoGradient,
            shadowColor: ClayColors.skyDeep,
            radius: ClayRadius.lg,
            padding: const EdgeInsets.all(ClaySpace.s20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  ImpostorStrings.addWordPairHeader,
                  style: ClayText.title.copyWith(color: c.ink),
                ),
                const SizedBox(height: ClaySpace.s12),
                _WordInputBox(
                  controller: _firstController,
                  labelText: ImpostorStrings.firstWordHint,
                ),
                const SizedBox(height: ClaySpace.s10),
                _WordInputBox(
                  controller: _secondController,
                  labelText: ImpostorStrings.secondWordHint,
                ),
                if (_feedbackMessage != null) ...[
                  const SizedBox(height: ClaySpace.s10),
                  Semantics(
                    liveRegion: true,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ClaySpace.s12,
                        vertical: ClaySpace.s8,
                      ),
                      decoration: BoxDecoration(
                        color: _isError
                            ? ClayColors.coralLight
                            : ClayColors.mintLight,
                        borderRadius: BorderRadius.circular(ClayRadius.sm),
                      ),
                      child: Text(
                        _feedbackMessage!,
                        style: ClayText.caption.copyWith(color: c.ink),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: ClaySpace.s14),
                ClayButton(
                  label: ImpostorStrings.addWordPairButton,
                  icon: Icons.add_circle_rounded,
                  onTap: () => _submitNewPair(wordBank),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 2. Daftar pasangan kata buatan sendiri
        EntranceAnimation(
          index: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SectionTitle(ImpostorStrings.customWordsHeader),
                  ClayBadge(
                    text: ImpostorStrings.wordCountBadge(customPairs.length),
                    backgroundColor: ClayColors.lavenderLight,
                    textColor: c.ink,
                  ),
                ],
              ),
              const SizedBox(height: ClaySpace.s10),
              if (customPairs.isEmpty)
                ClaySurface(
                  color: c.surface,
                  radius: ClayRadius.md,
                  padding: const EdgeInsets.all(ClaySpace.s16),
                  child: Text(
                    ImpostorStrings.emptyCustomWords,
                    style: ClayText.caption.copyWith(color: c.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                )
              else
                for (var i = 0; i < customPairs.length; i++) ...[
                  if (i > 0) const SizedBox(height: ClaySpace.s10),
                  _WordPairTile(
                    pair: customPairs[i],
                    onDelete: () => wordBank.removeCustomPair(customPairs[i]),
                  ),
                ],
            ],
          ),
        ),
        const SizedBox(height: ClaySpace.s20),

        // 3. Daftar pasangan kata bawaan (30)
        EntranceAnimation(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SectionLabel(ImpostorStrings.defaultWordsHeader),
                  ClayBadge(
                    text: ImpostorStrings.wordCountBadge(defaultPairs.length),
                    backgroundColor: c.well,
                    textColor: c.ink,
                  ),
                ],
              ),
              const SizedBox(height: ClaySpace.s10),
              for (var i = 0; i < defaultPairs.length; i++) ...[
                if (i > 0) const SizedBox(height: ClaySpace.s10),
                _WordPairTile(pair: defaultPairs[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _WordInputBox extends StatelessWidget {
  const _WordInputBox({
    required this.controller,
    required this.labelText,
  });

  final TextEditingController controller;
  final String labelText;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClaySurface(
      color: ClayColors.white,
      radius: ClayRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: ClaySpace.s14,
        vertical: ClaySpace.s6,
      ),
      child: TextField(
        controller: controller,
        style: ClayText.cardTitleSm.copyWith(color: c.ink),
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          isDense: true,
          labelText: labelText,
          labelStyle: ClayText.caption.copyWith(color: c.secondaryText),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

class _WordPairTile extends StatelessWidget {
  const _WordPairTile({
    required this.pair,
    this.onDelete,
  });

  final WordPair pair;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return ClaySurface(
      color: c.surface,
      radius: ClayRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: ClaySpace.s14,
        vertical: ClaySpace.s10,
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    pair.first,
                    style: ClayText.cardTitleSm.copyWith(color: c.ink),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: ClaySpace.s8),
                  child: ExcludeSemantics(
                    child: Icon(
                      Icons.swap_horiz_rounded,
                      size: 18,
                      color: c.secondaryText,
                    ),
                  ),
                ),
                Flexible(
                  child: Text(
                    pair.second,
                    style: ClayText.cardTitleSm.copyWith(color: c.ink),
                  ),
                ),
              ],
            ),
          ),
          if (onDelete != null) ...[
            const SizedBox(width: ClaySpace.s8),
            ClayPressable(
              onTap: onDelete!,
              semanticLabel: ImpostorStrings.deletePairSemanticLabel(
                pair.first,
                pair.second,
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
    );
  }
}
