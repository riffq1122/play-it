import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/services/app_audio_service.dart';
import '../../../core/strings/app_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../settings/providers/settings_controller.dart';

class _DockItemData {
  const _DockItemData({
    required this.icon,
    required this.semanticLabel,
  });

  final IconData icon;
  final String semanticLabel;
}

List<_DockItemData> get _dockItems => [
  _DockItemData(
    icon: Icons.menu_book_rounded,
    semanticLabel: AppStrings.navWordBankSemanticLabel,
  ),
  _DockItemData(
    icon: Icons.home_rounded,
    semanticLabel: AppStrings.navHomeSemanticLabel,
  ),
  _DockItemData(
    icon: Icons.settings_rounded,
    semanticLabel: AppStrings.navSettingsSemanticLabel,
  ),
];

/// Floating pill navigation dock with three icon-only destinations.
class ClayBottomDock extends StatelessWidget {
  const ClayBottomDock({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  bool _isHapticsEnabled(BuildContext context) {
    try {
      return Provider.of<SettingsController>(context, listen: false)
          .hapticsEnabled;
    } on ProviderNotFoundException {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      context.watch<SettingsController>();
    } on ProviderNotFoundException {
      // Fallback safely when tested outside PlayItApp
    }
    final c = context.clay;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final items = _dockItems;

    return ClaySurface(
      color: ClayColors.white,
      shadowColor: ClayColors.navy,
      radius: ClayRadius.pill,
      padding: const EdgeInsets.symmetric(
        horizontal: ClaySpace.s8,
        vertical: ClaySpace.s6,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: ClaySpace.s4),
            _DockItemButton(
              icon: items[i].icon,
              semanticLabel: items[i].semanticLabel,
              isActive: currentIndex == i,
              inactiveColor: c.secondaryText,
              disableAnimations: disableAnimations,
              onTap: () {
                if (_isHapticsEnabled(context)) {
                  HapticFeedback.lightImpact();
                }
                AppAudioService.instance.playSfx(SfxType.tap);
                onTap(i);
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _DockItemButton extends StatelessWidget {
  const _DockItemButton({
    required this.icon,
    required this.semanticLabel,
    required this.isActive,
    required this.inactiveColor,
    required this.disableAnimations,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final bool isActive;
  final Color inactiveColor;
  final bool disableAnimations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final child = isActive
        ? ClaySurface(
            color: ClayColors.primary,
            shadowColor: ClayColors.amberDeep,
            radius: ClayRadius.pill,
            width: 56,
            height: ClaySize.minTouch,
            child: Center(
              child: Icon(
                icon,
                color: ClayColors.navy,
                size: 24,
              ),
            ),
          )
        : SizedBox(
            width: 52,
            height: ClaySize.minTouch,
            child: Center(
              child: Icon(
                icon,
                color: inactiveColor,
                size: 22,
              ),
            ),
          );

    return Semantics(
      button: true,
      selected: isActive,
      label: semanticLabel,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: disableAnimations ? Duration.zero : ClayDurations.route,
          curve: Curves.easeOutCubic,
          width: isActive ? 56 : 52,
          height: ClaySize.minTouch,
          child: child,
        ),
      ),
    );
  }
}
