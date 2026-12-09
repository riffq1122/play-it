import 'package:flutter/material.dart';

import '../../../core/strings/impostor_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';

class HandSlapGuideDrawer extends StatefulWidget {
  const HandSlapGuideDrawer({super.key});

  @override
  State<HandSlapGuideDrawer> createState() => _HandSlapGuideDrawerState();
}

class _HandSlapGuideDrawerState extends State<HandSlapGuideDrawer> {
  static const List<String> _howToPlaySteps = [
    'Perhatikan ikan di area tengah yang sedang tertutup jaring laba-laba.',
    'Saat jaring terbuka, segeralah berebut menekan tombol cakar masing-masing secepat mungkin.',
    'Pemain tercepat yang menekan tombol akan berhasil menangkap ikan dan mendapatkan 1 poin.',
  ];

  static const List<String> _ruleItems = [
    'Menekan tombol saat jaring masih tertutup akan membuat cakar kepentok dan terkena penalti gerak lambat.',
    'Permainan berakhir saat ada pemain pertama yang berhasil mencapai target poin (5, 7, atau 10 poin).',
    'Pemain dengan skor paling rendah di akhir permainan wajib menjalani tantangan hukuman yang sudah dipilih di awal.',
  ];

  int _selectedTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final isHowToPlay = _selectedTabIndex == 0;
    final items = isHowToPlay ? _howToPlaySteps : _ruleItems;
    final sectionTitle = isHowToPlay ? 'Cara Bermain:' : 'Aturan Permainan:';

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
                      color: ClayColors.coralDeep,
                      icon: Icons.menu_book_rounded,
                      iconColor: ClayColors.white,
                      iconSize: 20,
                    ),
                  ),
                  const SizedBox(width: ClaySpace.s12),
                  Expanded(
                    child: Text(
                      ImpostorStrings.guideHeaderTitle,
                      style: ClayText.title.copyWith(color: c.ink),
                    ),
                  ),
                  const SizedBox(width: ClaySpace.s8),
                  ClayPressable(
                    onTap: () => Navigator.of(context).pop(),
                    semanticLabel: ImpostorStrings.closeGuideTooltip,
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
                        label: ImpostorStrings.howToPlayTab,
                        semanticLabel:
                            ImpostorStrings.howToPlayTabSemanticLabel,
                        selected: isHowToPlay,
                        onTap: () => setState(() => _selectedTabIndex = 0),
                      ),
                    ),
                    const SizedBox(width: ClaySpace.s8),
                    Expanded(
                      child: _GuideTabOption(
                        label: ImpostorStrings.rulesTab,
                        semanticLabel: ImpostorStrings.rulesTabSemanticLabel,
                        selected: !isHowToPlay,
                        onTap: () => setState(() => _selectedTabIndex = 1),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: ClaySpace.s16),
              Text(
                sectionTitle,
                style: ClayText.cardTitleSm.copyWith(color: c.ink),
              ),
              const SizedBox(height: ClaySpace.s10),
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
                                    : ClayColors.coralLight,
                                radius: ClayRadius.pill,
                                width: 28,
                                height: 28,
                                child: Center(
                                  child: Text(
                                    '${i + 1}',
                                    style: ClayText.badge.copyWith(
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
