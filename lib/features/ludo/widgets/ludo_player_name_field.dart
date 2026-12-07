import 'package:flutter/material.dart';

import '../../../core/strings/ludo_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../models/ludo_models.dart';

class LudoPlayerNameField extends StatefulWidget {
  const LudoPlayerNameField({
    super.key,
    required this.index,
    required this.value,
    required this.playerColor,
    required this.hasDuplicateError,
    required this.onChanged,
    this.isLast = false,
  });

  final int index;
  final String value;
  final LudoPlayerColor playerColor;
  final bool hasDuplicateError;
  final ValueChanged<String> onChanged;
  final bool isLast;

  @override
  State<LudoPlayerNameField> createState() => _LudoPlayerNameFieldState();
}

class _LudoPlayerNameFieldState extends State<LudoPlayerNameField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant LudoPlayerNameField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.value,
        selection: TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final number = widget.index + 1;
    final iconColor = widget.playerColor == LudoPlayerColor.yellow
        ? ClayColors.navy
        : ClayColors.white;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClaySurface(
          color: widget.hasDuplicateError ? ClayColors.coralLight : c.surface,
          shadowColor: widget.hasDuplicateError ? ClayColors.coralDeep : null,
          radius: ClayRadius.md,
          padding: const EdgeInsets.symmetric(
            horizontal: ClaySpace.s12,
            vertical: ClaySpace.s8,
          ),
          child: Row(
            children: [
              ExcludeSemantics(
                child: ClaySphere(
                  diameter: 36,
                  color: widget.playerColor.color,
                  icon: Icons.person_rounded,
                  iconColor: iconColor,
                  iconSize: 18,
                ),
              ),
              const SizedBox(width: ClaySpace.s12),
              Expanded(
                child: TextField(
                  controller: _controller,
                  onChanged: widget.onChanged,
                  style: ClayText.cardTitleSm.copyWith(color: c.ink),
                  textInputAction: widget.isLast
                      ? TextInputAction.done
                      : TextInputAction.next,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: LudoStrings.playerNameFieldLabel(number),
                    labelStyle: ClayText.caption.copyWith(
                      color: c.secondaryText,
                    ),
                    hintText: LudoStrings.defaultPlayerName(number),
                    hintStyle: ClayText.caption.copyWith(
                      color: c.secondaryText,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: ClaySpace.s4,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: ClaySpace.s8),
              if (widget.hasDuplicateError)
                ExcludeSemantics(
                  child: Icon(
                    Icons.error_outline_rounded,
                    size: 20,
                    color: c.ink,
                  ),
                )
              else
                ClayBadge(
                  text: widget.playerColor.label,
                  backgroundColor: widget.playerColor.softColor,
                  textColor: ClayColors.navy,
                ),
            ],
          ),
        ),
        if (widget.hasDuplicateError) ...[
          const SizedBox(height: ClaySpace.s4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ClaySpace.s12),
            child: Text(
              LudoStrings.duplicateNameError,
              style: ClayText.caption.copyWith(color: c.ink),
            ),
          ),
        ],
      ],
    );
  }
}
