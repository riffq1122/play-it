import 'package:flutter/material.dart';

import '../../../core/strings/ludo_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../models/ludo_models.dart';
import 'ludo_color_theme.dart';
import 'ludo_dice_3d.dart';
import 'ludo_token_piece.dart';

/// Slot pemain di samping masing-masing kandang (ikon bidak + kotak dadu 3D).
/// Dadu hanya tampil di kotak dadu milik pemain yang sedang mendapat giliran.
class LudoPlayerSlot extends StatelessWidget {
  const LudoPlayerSlot({
    super.key,
    required this.color,
    required this.player,
    required this.alignRight,
    required this.isActiveTurn,
    required this.canRollDice,
    required this.isDiceAnimating,
    required this.diceValue,
    required this.rollId,
    required this.diceSpinDuration,
    required this.finishRank,
    required this.onRollDice,
  });

  final LudoColor color;
  final LudoPlayer? player;
  final bool alignRight;
  final bool isActiveTurn;
  final bool canRollDice;
  final bool isDiceAnimating;
  final int? diceValue;
  final int rollId;
  final Duration diceSpinDuration;
  final int finishRank;
  final ValueChanged<bool> onRollDice;

  @override
  Widget build(BuildContext context) {
    if (player == null) {
      return const SizedBox.shrink();
    }

    final c = context.clay;
    final activePlayer = player!;

    final tokenBadge = ExcludeSemantics(
      child: LudoTokenPiece(
        color: color,
        size: 26,
      ),
    );

    final playerInfo = Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment:
            alignRight ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            activePlayer.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: alignRight ? TextAlign.right : TextAlign.left,
            style: ClayText.cardTitleSm.copyWith(color: c.ink),
          ),
          if (finishRank > 0) ...[
            const SizedBox(height: 2),
            Text(
              LudoStrings.rankLabel(finishRank),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: alignRight ? TextAlign.right : TextAlign.left,
              style: ClayText.caption.copyWith(color: c.ink),
            ),
          ],
        ],
      ),
    );

    final diceBox = _PlayerDiceSlotBox(
      key: ValueKey('dice_slot_${color.name}'),
      isActiveTurn: isActiveTurn,
      canRollDice: canRollDice,
      isDiceAnimating: isDiceAnimating,
      diceValue: diceValue,
      rollId: rollId,
      spinDuration: diceSpinDuration,
      onRollDice: onRollDice,
    );

    return Container(
      key: ValueKey('player_slot_${color.name}'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ClayRadius.md),
        border: Border.all(
          color: isActiveTurn ? ClayColors.navy : Colors.transparent,
          width: ClaySize.border,
        ),
      ),
      child: ClaySurface(
        color: isActiveTurn ? color.surfaceLight : c.surface,
        gradient: isActiveTurn ? color.gradient : null,
        shadowColor: isActiveTurn ? color.deepAccent : null,
        radius: ClayRadius.md,
        padding: const EdgeInsets.symmetric(
          horizontal: ClaySpace.s10,
          vertical: ClaySpace.s8,
        ),
        child: Row(
          children: alignRight
              ? [
                  diceBox,
                  const SizedBox(width: ClaySpace.s8),
                  playerInfo,
                  const SizedBox(width: ClaySpace.s8),
                  tokenBadge,
                ]
              : [
                  tokenBadge,
                  const SizedBox(width: ClaySpace.s8),
                  playerInfo,
                  const SizedBox(width: ClaySpace.s8),
                  diceBox,
                ],
        ),
      ),
    );
  }
}

class _PlayerDiceSlotBox extends StatelessWidget {
  const _PlayerDiceSlotBox({
    super.key,
    required this.isActiveTurn,
    required this.canRollDice,
    required this.isDiceAnimating,
    required this.diceValue,
    required this.rollId,
    required this.spinDuration,
    required this.onRollDice,
  });

  final bool isActiveTurn;
  final bool canRollDice;
  final bool isDiceAnimating;
  final int? diceValue;
  final int rollId;
  final Duration spinDuration;
  final ValueChanged<bool> onRollDice;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    // Dadu hanya tampil di slot pemain yang sedang giliran
    if (!isActiveTurn) {
      return Container(
        width: ClaySize.minTouch,
        height: ClaySize.minTouch,
        decoration: BoxDecoration(
          color: c.well,
          borderRadius: BorderRadius.circular(ClayRadius.sm),
          border: Border.all(color: c.border),
        ),
      );
    }

    final slotWell = Container(
      width: ClaySize.minTouch,
      height: ClaySize.minTouch,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.well,
        borderRadius: BorderRadius.circular(ClayRadius.sm),
        border: Border.all(
          color: canRollDice
              ? ClayColors.navy.withValues(alpha: 0.45)
              : c.border,
          width: canRollDice ? 1.5 : 1.0,
        ),
      ),
      child: LudoDice3D(
        value: diceValue,
        rollId: rollId,
        isAnimating: isDiceAnimating,
        size: 30,
        spinDuration: spinDuration,
      ),
    );

    if (canRollDice) {
      return ClayPressable(
        key: const ValueKey('active_dice_button'),
        onTap: () => onRollDice(reduceMotion),
        semanticLabel: LudoStrings.rollDiceButton,
        builder: (context, _) => slotWell,
      );
    }

    return Semantics(
      key: const ValueKey('active_dice_locked'),
      label: LudoStrings.diceResultLabel(diceValue),
      child: slotWell,
    );
  }
}
