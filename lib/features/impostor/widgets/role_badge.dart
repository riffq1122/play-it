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
    final isImpostor = role == Role.impostor;

    final bgColor = isImpostor ? ClayColors.coralLight : ClayColors.mintLight;
    final iconData = isImpostor
        ? Icons.person_search_rounded
        : Icons.groups_rounded;
    final label = isImpostor
        ? ImpostorStrings.roleImpostor
        : ImpostorStrings.roleCivilian;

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
