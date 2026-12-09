import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/strings/impostor_strings.dart';
import '../../../core/strings/spin_wheel_strings.dart';
import '../../../core/strings/tod_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_button.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../impostor/widgets/impostor_scaffold.dart';
import '../../spin_wheel/screens/spin_wheel_punishment_screen.dart';
import '../../tod/models/tod_card.dart';
import '../../tod/providers/tod_bank_controller.dart';
import '../../tod/widgets/tod_deck_picker.dart';
import '../../tod/widgets/tod_flip_card.dart';
import '../models/barricade_models.dart';

/// Titik pemanggilan terpusat untuk membuka tantangan hukuman di akhir permainan Barricade.
/// Mengembalikan `true` apabila seluruh giliran hukuman pemain kalah telah diselesaikan.
Future<bool> openPunishment(
  BuildContext context,
  BarricadePunishmentType type,
  List<BarricadePlayer> losingPlayers,
) async {
  if (losingPlayers.isEmpty) return true;

  switch (type) {
    case BarricadePunishmentType.tod:
      final completed = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => BarricadeTodPunishmentScreen(
            losingPlayers: List<BarricadePlayer>.unmodifiable(losingPlayers),
          ),
        ),
      );
      return completed ?? false;
    case BarricadePunishmentType.spinWheel:
      final names =
          losingPlayers.map((player) => player.name).toList(growable: false);
      final completed = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => SpinWheelPunishmentScreen(
            loserNames: names,
            subtitle: SpinWheelStrings.punishmentSubtitle,
          ),
        ),
      );
      return completed ?? false;
  }
}

/// Layar tantangan Truth or Dare untuk pemain yang kalah di Barricade.
/// Memakai ulang `TodBankController`, `TodDeckPicker`, dan `TodFlipCard` dari `lib/features/tod/`
/// dengan alur giliran satu per satu seperti `ChallengeTodScreen` pada Impostor.
class BarricadeTodPunishmentScreen extends StatefulWidget {
  const BarricadeTodPunishmentScreen({
    super.key,
    required this.losingPlayers,
  });

  final List<BarricadePlayer> losingPlayers;

  @override
  State<BarricadeTodPunishmentScreen> createState() =>
      _BarricadeTodPunishmentScreenState();
}

class _BarricadeTodPunishmentScreenState
    extends State<BarricadeTodPunishmentScreen> {
  int _currentTurnIndex = 0;
  TodPrompt? _drawnPrompt;

  bool get _isLastPlayer =>
      _currentTurnIndex >= widget.losingPlayers.length - 1;

  void _pickDeck(TodType type) {
    final prompt = context.read<TodBankController>().drawPrompt(type);
    setState(() => _drawnPrompt = prompt);
  }

  void _nextTurnOrFinish() {
    if (_isLastPlayer) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _currentTurnIndex += 1;
      _drawnPrompt = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final currentLoser = widget.losingPlayers[_currentTurnIndex];

    return ImpostorScaffold(
      title: TodStrings.title,
      subtitle: TodStrings.impostorChallengeSubtitle,
      onBack: () => Navigator.of(context).pop(false),
      children: [
        EntranceAnimation(
          index: 0,
          child: ClaySurface(
            color: ClayColors.violetLight,
            gradient: ClayColors.todGradient,
            shadowColor: ClayColors.violetDeep,
            radius: ClayRadius.md,
            padding: const EdgeInsets.all(ClaySpace.s16),
            child: Row(
              children: [
                const ClaySphere(
                  diameter: 44,
                  color: ClayColors.violetDeep,
                  icon: Icons.person_rounded,
                  iconSize: 22,
                ),
                const SizedBox(width: ClaySpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ImpostorStrings.turnOf(currentLoser.name),
                        style: ClayText.cardTitle.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: ClaySpace.s4),
                      ClayBadge(
                        text: ImpostorStrings.challengeTurnProgress(
                          _currentTurnIndex + 1,
                          widget.losingPlayers.length,
                        ),
                        backgroundColor: ClayColors.white,
                        textColor: c.ink,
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
              label: _isLastPlayer
                  ? TodStrings.finishChallengesButton
                  : TodStrings.nextLoserButton,
              icon: Icons.check_circle_rounded,
              onTap: _nextTurnOrFinish,
            ),
          ),
        ],
      ],
    );
  }
}

