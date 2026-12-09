import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/strings/hand_slap_strings.dart';
import '../../core/strings/impostor_strings.dart';
import '../../core/strings/spin_wheel_strings.dart';
import '../../core/strings/tod_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_badge.dart';
import '../../widgets/clay/clay_button.dart';
import '../../widgets/clay/clay_sphere.dart';
import '../../widgets/clay/clay_surface.dart';
import '../../widgets/clay/entrance_animation.dart';
import '../impostor/widgets/impostor_scaffold.dart';
import '../spin_wheel/screens/spin_wheel_punishment_screen.dart';
import '../tod/models/tod_card.dart';
import '../tod/providers/tod_bank_controller.dart';
import '../tod/widgets/tod_deck_picker.dart';
import '../tod/widgets/tod_flip_card.dart';

/// Jenis hukuman yang tersedia di Hand Slap.
enum PunishmentType { tod, spinWheel }

/// Titik pemanggilan terpusat untuk membuka layar hukuman berdasarkan [type].
/// Mengembalikan `true` jika seluruh rangkaian hukuman telah diselesaikan.
Future<bool> openPunishment(
  BuildContext context,
  PunishmentType type,
  List<int> playerIndexes,
) async {
  if (playerIndexes.isEmpty) return true;

  switch (type) {
    case PunishmentType.tod:
      final completed = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => HandSlapTodPunishmentScreen(
            playerIndexes: List<int>.unmodifiable(playerIndexes),
          ),
        ),
      );
      return completed ?? false;
    case PunishmentType.spinWheel:
      final names = playerIndexes
          .map((index) => HandSlapStrings.playerFullName(index + 1))
          .toList(growable: false);
      final completed = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (_) => SpinWheelPunishmentScreen(
            loserNames: names,
            subtitle: SpinWheelStrings.handSlapPunishmentSubtitle,
          ),
        ),
      );
      return completed ?? false;
  }
}

/// Layar hukuman Truth or Dare untuk Hand Slap yang memakai ulang komponen TOD
/// (`TodBankController`, `TodDeckPicker`, `TodFlipCard`) mengikuti pola
/// `ChallengeTodScreen` milik Impostor.
class HandSlapTodPunishmentScreen extends StatefulWidget {
  const HandSlapTodPunishmentScreen({
    super.key,
    required this.playerIndexes,
  });

  final List<int> playerIndexes;

  @override
  State<HandSlapTodPunishmentScreen> createState() =>
      _HandSlapTodPunishmentScreenState();
}

class _HandSlapTodPunishmentScreenState
    extends State<HandSlapTodPunishmentScreen> {
  int _currentTurnIndex = 0;
  TodPrompt? _drawnPrompt;

  bool get _isLastPlayer =>
      _currentTurnIndex >= widget.playerIndexes.length - 1;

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
    final currentPlayerIndex = widget.playerIndexes[_currentTurnIndex];
    final currentPlayerName =
        HandSlapStrings.playerFullName(currentPlayerIndex + 1);

    return ImpostorScaffold(
      title: TodStrings.title,
      subtitle: 'Hukuman untuk pemain dengan skor terendah',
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
                        ImpostorStrings.turnOf(currentPlayerName),
                        style: ClayText.cardTitle.copyWith(color: c.ink),
                      ),
                      const SizedBox(height: ClaySpace.s4),
                      ClayBadge(
                        text: ImpostorStrings.challengeTurnProgress(
                          _currentTurnIndex + 1,
                          widget.playerIndexes.length,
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

