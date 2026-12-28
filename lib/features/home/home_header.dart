import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../core/strings/app_locale.dart';
import '../../core/strings/app_strings.dart';
import '../../theme/clay_colors.dart';
import '../../theme/clay_responsive.dart';
import '../../theme/clay_text.dart';
import '../../theme/clay_tokens.dart';
import '../../widgets/clay/clay_pressable.dart';
import '../../widgets/clay/clay_surface.dart';
import '../settings/providers/settings_controller.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final r = ClayResponsive.of(context);
    final settings = context.watch<SettingsController>();
    final currentLang = settings.language;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClaySurface(
          color: ClayColors.white,
          shadowColor: ClayColors.lavenderDeep,
          radius: ClayRadius.sm,
          width: r.logoSize,
          height: r.logoSize,
          padding: const EdgeInsets.all(4),
          child: Center(
            child: SvgPicture.asset(
              'assets/svg/app_logo.svg',
              fit: BoxFit.contain,
              semanticsLabel: AppStrings.appName,
            ),
          ),
        ),
        const SizedBox(width: ClaySpace.s12),
        Expanded(
          child: Text(
            AppStrings.appName,
            style: ClayText.headline.copyWith(color: c.ink),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: ClaySpace.s8),
        _HomeLanguageQuickToggle(
          key: const ValueKey('home_language_toggle'),
          currentLanguage: currentLang,
          onSelect: settings.setLanguage,
        ),
      ],
    );
  }
}

class _HomeLanguageQuickToggle extends StatelessWidget {
  const _HomeLanguageQuickToggle({
    super.key,
    required this.currentLanguage,
    required this.onSelect,
  });

  final AppLanguage currentLanguage;
  final ValueChanged<AppLanguage> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.well,
        borderRadius: BorderRadius.circular(ClayRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LangPillSegment(
            key: const ValueKey('home_lang_id'),
            language: AppLanguage.id,
            selected: currentLanguage == AppLanguage.id,
            onTap: () => onSelect(AppLanguage.id),
          ),
          const SizedBox(width: 2),
          _LangPillSegment(
            key: const ValueKey('home_lang_en'),
            language: AppLanguage.en,
            selected: currentLanguage == AppLanguage.en,
            onTap: () => onSelect(AppLanguage.en),
          ),
        ],
      ),
    );
  }
}

class _LangPillSegment extends StatelessWidget {
  const _LangPillSegment({
    super.key,
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Semantics(
      selected: selected,
      child: ClayPressable(
        onTap: onTap,
        minTouchSize: 36,
        semanticLabel: AppStrings.selectLanguageSemanticLabel(language),
        builder: (context, pressed) {
          if (!selected) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ClaySpace.s10,
                vertical: ClaySpace.s6,
              ),
              child: Text(
                language.shortLabel,
                style: ClayText.badge.copyWith(color: c.secondaryText),
              ),
            );
          }

          return ClaySurface(
            color: ClayColors.primary,
            shadowColor: ClayColors.amberDeep,
            radius: ClayRadius.pill,
            pressed: pressed,
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s10,
              vertical: ClaySpace.s6,
            ),
            child: Text(
              language.shortLabel,
              style: ClayText.badge.copyWith(color: ClayColors.navy),
            ),
          );
        },
      ),
    );
  }
}
