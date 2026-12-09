import 'package:flutter/material.dart';

import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';

class PlayerNameField extends StatefulWidget {
  const PlayerNameField({
    super.key,
    required this.index,
    required this.value,
    required this.hasDuplicateError,
    required this.onChanged,
  });

  final int index;
  final String value;
  final bool hasDuplicateError;
  final ValueChanged<String> onChanged;

  @override
  State<PlayerNameField> createState() => _PlayerNameFieldState();
}

class _PlayerNameFieldState extends State<PlayerNameField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant PlayerNameField oldWidget) {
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
    final sphereColor = ClayColors.players[widget.index % ClayColors.players.length];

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
                  color: sphereColor,
                  icon: Icons.person_rounded,
                  iconSize: 18,
                ),
              ),
              const SizedBox(width: ClaySpace.s12),
              Expanded(
                child: TextField(
                  controller: _controller,
                  onChanged: widget.onChanged,
                  style: ClayText.cardTitleSm.copyWith(color: c.ink),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: ImpostorStrings.playerNameFieldLabel(number),
                    labelStyle: ClayText.caption.copyWith(
                      color: c.secondaryText,
                    ),
                    hintText: ImpostorStrings.defaultPlayerName(number),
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
              if (widget.hasDuplicateError) ...[
                const SizedBox(width: ClaySpace.s8),
                ExcludeSemantics(
                  child: Icon(
                    Icons.error_outline_rounded,
                    size: 20,
                    color: c.ink,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (widget.hasDuplicateError) ...[
          const SizedBox(height: ClaySpace.s4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ClaySpace.s12),
            child: Text(
              ImpostorStrings.duplicateNameError,
              style: ClayText.caption.copyWith(color: c.ink),
            ),
          ),
        ],
      ],
    );
  }
}
