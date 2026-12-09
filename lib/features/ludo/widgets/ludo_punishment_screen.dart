import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/strings/impostor_strings.dart';
import '../../../core/strings/ludo_strings.dart';
import '../../../core/strings/tod_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../impostor/widgets/impostor_scaffold.dart';
import '../../tod/models/tod_card.dart';
import '../../tod/providers/tod_bank_controller.dart';
import '../../tod/widgets/tod_deck_picker.dart';
import '../../tod/widgets/tod_flip_card.dart';
import '../models/ludo_models.dart';
import 'ludo_color_theme.dart';
import 'ludo_token_piece.dart';

/// Layar hukuman Truth or Dare untuk pemain peringkat terakhir Ludo.
/// Memakai ulang komponen TOD bersama (`TodBankController`, `TodDeckPicker`,
/// `TodFlipCard`) mengikuti pola Impostor dan Hand Slap.
class LudoPunishmentScreen extends StatefulWidget {
  const LudoPunishmentScreen({
    super.key,
    required this.loserPlayer,
  });

  final LudoPlayer loserPlayer;

  @override
  State<LudoPunishmentScreen> createState() => _LudoPunishmentScreenState();
}

class _LudoPunishmentScreenState extends State<LudoPunishmentScreen> {
  TodPrompt? _drawnPrompt;

  void _pickDeck(TodType type) {
    final prompt = context.read<TodBankController>().drawPrompt(type);
    setState(() => _drawnPrompt = prompt);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final loser = widget.loserPlayer;

    return ImpostorScaffold(
      title: TodStrings.title,
      subtitle: LudoStrings.punishmentSubtitle,
      onBack: () => Navigator.of(context).pop(false),
      children: [
        EntranceAnimation(
          index: 0,
          child: ClaySurface(
            color: loser.color.surfaceLight,
            gradient: loser.color.gradient,
            shadowColor: loser.color.deepAccent,
            radius: ClayRadius.md,
            padding: const EdgeInsets.all(ClaySpace.s16),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: LudoTokenPiece(
                    color: loser.color,
                    size: 40,
                  ),
                ),
                const SizedBox(width: ClaySpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ImpostorStrings.turnOf(loser.name),
                        style: ClayText.cardTitle.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: ClaySpace.s4),
                      const ClayBadge(
                        text: LudoStrings.punishmentLastPlaceBadge,
                        backgroundColor: ClayColors.white,
                        textColor: ClayColors.navy,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: ClaySpace.s20),
        if (_drawnPrompt == null)
          EntranceAnimation(
            index: 1,
            child: ClaySurface(
              color: c.surface,
              radius: ClayRadius.lg,
              padding: const EdgeInsets.all(ClaySpace.s20),
              child: TodDeckPicker(onPick: _pickDeck),
            ),
          )
        else ...[
          EntranceAnimation(
            index: 1,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 290),
                child: TodFlipCard(prompt: _drawnPrompt!),
              ),
            ),
          ),
          const SizedBox(height: ClaySpace.s20),
          EntranceAnimation(
            index: 2,
            child: ClayButton(
              label: TodStrings.finishChallengesButton,
              icon: Icons.check_circle_rounded,
              onTap: () => Navigator.of(context).pop(true),
            ),
          ),
        ],
      ],
    );
  }
}
