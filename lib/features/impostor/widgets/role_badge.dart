import 'package:flutter/material.dart';

import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../widgets/clay/clay_badge.dart';
import '../models/role.dart';

class RoleBadge extends StatelessWidget {
  const RoleBadge({
    super.key,
    required this.role,
    this.excludeSemantics = false,
  });

  final Role role;
  final bool excludeSemantics;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    final Color bgColor;
    final IconData iconData;
    final String label;

    switch (role) {
      case Role.civilian:
        bgColor = ClayColors.mintLight;
        iconData = Icons.groups_rounded;
        label = ImpostorStrings.roleCivilian;
        break;
      case Role.impostor:
        bgColor = ClayColors.coralLight;
        iconData = Icons.person_search_rounded;
        label = ImpostorStrings.roleImpostor;
        break;
      case Role.mrWhite:
        bgColor = ClayColors.lavenderLight;
        iconData = Icons.help_outline_rounded;
        label = ImpostorStrings.roleMrWhite;
        break;
    }

    return ClayBadge(
      text: label,
      backgroundColor: bgColor,
      textColor: c.ink,
      excludeSemantics: excludeSemantics,
      leading: ExcludeSemantics(
        child: Icon(
          iconData,
          size: 14,
          color: c.ink,
        ),
      ),
    );
  }
}
