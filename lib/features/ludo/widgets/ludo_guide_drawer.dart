import 'package:flutter/material.dart';

import '../../../core/strings/ludo_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';

class LudoGuideDrawer extends StatefulWidget {
  const LudoGuideDrawer({super.key});

  @override
  State<LudoGuideDrawer> createState() => _LudoGuideDrawerState();
}

class _LudoGuideDrawerState extends State<LudoGuideDrawer> {
  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final isHowToPlay = _selectedTabIndex == 0;
    final items = isHowToPlay
        ? LudoStrings.howToPlaySteps
        : LudoStrings.ruleItems;

    return Drawer(
      backgroundColor: c.background,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(ClaySpace.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const ExcludeSemantics(
                    child: ClaySphere(
                      diameter: 40,
                      color: ClayColors.skyDeep,
                      icon: Icons.casino_rounded,
                      iconColor: ClayColors.white,
                      iconSize: 20,
                    ),
                  ),
                  const SizedBox(width: ClaySpace.s12),
                  Expanded(
                    child: Text(
                      LudoStrings.guideHeaderTitle,
                      style: ClayText.title.copyWith(color: c.ink),
                    ),
                  ),
                  const SizedBox(width: ClaySpace.s8),
                  ClayPressable(
                    onTap: () => Navigator.of(context).pop(),
                    semanticLabel: LudoStrings.closeGuideTooltip,
                    builder: (context, pressed) => ClaySurface(
                      color: ClayColors.white,
                      shadowColor: ClayColors.skyDeep,
                      radius: ClayRadius.sm,
                      pressed: pressed,
                      width: ClaySize.minTouch,
                      height: ClaySize.minTouch,
                      child: Center(
                        child: ExcludeSemantics(
                          child: Icon(
                            Icons.close_rounded,
                            size: 22,
                            color: c.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: ClaySpace.s20),
              Container(
                padding: const EdgeInsets.all(ClaySpace.s4),
                decoration: BoxDecoration(
                  color: c.well,
                  borderRadius: BorderRadius.circular(ClayRadius.md),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _GuideTabOption(
                        label: LudoStrings.howToPlayTab,
                        semanticLabel: LudoStrings.howToPlayTabSemanticLabel,
                        selected: isHowToPlay,
                        onTap: () => setState(() => _selectedTabIndex = 0),
                      ),
                    ),
                    const SizedBox(width: ClaySpace.s8),
                    Expanded(
                      child: _GuideTabOption(
                        label: LudoStrings.rulesTab,
                        semanticLabel: LudoStrings.rulesTabSemanticLabel,
                        selected: !isHowToPlay,
                        onTap: () => setState(() => _selectedTabIndex = 1),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ClaySpace.s16),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0) const SizedBox(height: ClaySpace.s10),
                        ClaySurface(
                          color: c.surface,
                          radius: ClayRadius.md,
                          padding: const EdgeInsets.all(ClaySpace.s12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClaySurface(
                                color: isHowToPlay
                                    ? ClayColors.skyLight
                                    : ClayColors.amberLight,
                                radius: ClayRadius.pill,
                                width: 28,
                                height: 28,
                                child: Center(
                                  child: isHowToPlay
                                      ? Text(
                                          '${i + 1}',
                                          style: ClayText.badge.copyWith(
                                            color: ClayColors.navy,
                                          ),
                                        )
                                      : const ExcludeSemantics(
                                          child: Icon(
                                            Icons.check_rounded,
                                            size: 16,
                                            color: ClayColors.navy,
                                          ),
                                        ),
                                ),
                              ),
                              const SizedBox(width: ClaySpace.s12),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: ClaySpace.s4,
                                  ),
                                  child: Text(
                                    items[i],
                                    style: ClayText.caption.copyWith(
                                      color: c.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideTabOption extends StatelessWidget {
  const _GuideTabOption({
    required this.label,
    required this.semanticLabel,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String semanticLabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Semantics(
      selected: selected,
      child: ClayPressable(
        onTap: onTap,
        semanticLabel: semanticLabel,
        builder: (context, pressed) {
          if (!selected) {
            return ConstrainedBox(
              constraints: const BoxConstraints(minHeight: ClaySize.minTouch),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ClaySpace.s12,
                    vertical: ClaySpace.s10,
                  ),
                  child: Text(
                    label,
                    style: ClayText.button.copyWith(color: c.secondaryText),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }

          return ClaySurface(
            color: ClayColors.primary,
            shadowColor: ClayColors.amberDeep,
            radius: ClayRadius.sm,
            pressed: pressed,
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s12,
              vertical: ClaySpace.s10,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 28),
              child: Center(
                child: Text(
                  label,
                  style: ClayText.button.copyWith(color: ClayColors.navy),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

