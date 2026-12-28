import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import '../../../core/strings/app_locale.dart';
import '../../../core/strings/app_strings.dart';
import '../../../theme/clay_colors.dart';
import '../../../theme/clay_responsive.dart';
import '../../../theme/clay_text.dart';
import '../../../theme/clay_tokens.dart';
import '../../../widgets/clay/clay_pressable.dart';
import '../../../widgets/clay/clay_sphere.dart';
import '../../../widgets/clay/clay_surface.dart';
import '../../../widgets/clay/clay_switch.dart';
import '../../../widgets/clay/entrance_animation.dart';
import '../../home/section_heading.dart';
import '../../impostor/providers/word_bank_controller.dart';
import '../../spin_wheel/providers/spin_wheel_controller.dart';
import '../../tod/providers/tod_bank_controller.dart';
import '../providers/settings_controller.dart';

/// Halaman pengaturan preferensi bermain dan manajemen data lokal.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _showResetDialog(BuildContext context) async {
    final c = context.clay;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(ClaySpace.s20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: ClaySize.maxContentWidth,
            ),
            child: ClaySurface(
              color: c.surface,
              radius: ClayRadius.lg,
              padding: const EdgeInsets.all(ClaySpace.s20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppStrings.resetDialogTitle,
                    style: ClayText.title.copyWith(color: c.ink),
                  ),
                  const SizedBox(height: ClaySpace.s8),
                  Text(
                    AppStrings.resetDialogMessage,
                    style: ClayText.caption.copyWith(color: c.secondaryText),
                  ),
                  const SizedBox(height: ClaySpace.s20),
                  Row(
                    children: [
                      Expanded(
                        child: ClayPressable(
                          onTap: () => Navigator.of(dialogContext).pop(),
                          semanticLabel: AppStrings.resetCancelButton,
                          builder: (context, pressed) {
                            return ClaySurface(
                              color: c.well,
                              radius: ClayRadius.pill,
                              pressed: pressed,
                              padding: const EdgeInsets.symmetric(
                                horizontal: ClaySpace.s16,
                                vertical: ClaySpace.s12,
                              ),
                              child: Center(
                                child: Text(
                                  AppStrings.resetCancelButton,
                                  style: ClayText.button.copyWith(color: c.ink),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: ClaySpace.s12),
                      Expanded(
                        child: ClayPressable(
                          onTap: () async {
                            final wordBank = context.read<WordBankController>();
                            final todBank = context.read<TodBankController>();
                            final spinWheel =
                                context.read<SpinWheelController>();
                            final messenger = ScaffoldMessenger.of(context);

                            await Future.wait([
                              wordBank.clearCustomWord(),
                              todBank.clearCustomPrompts(),
                              spinWheel.clearCustomItems(),
                            ]);

                            if (dialogContext.mounted) {
                              Navigator.of(dialogContext).pop();
                            }
                            if (context.mounted) {
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(
                                    AppStrings.resetSuccessSnackbar,
                                  ),
                                ),
                              );
                            }
                          },
                          semanticLabel: AppStrings.resetConfirmButton,
                          builder: (context, pressed) {
                            return ClaySurface(
                              color: ClayColors.primary,
                              shadowColor: ClayColors.amberDeep,
                              radius: ClayRadius.pill,
                              pressed: pressed,
                              padding: const EdgeInsets.symmetric(
                                horizontal: ClaySpace.s16,
                                vertical: ClaySpace.s12,
                              ),
                              child: Center(
                                child: Text(
                                  AppStrings.resetConfirmButton,
                                  style: ClayText.button.copyWith(
                                    color: ClayColors.navy,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final r = ClayResponsive.of(context);
    final settings = context.watch<SettingsController>();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: ClaySize.maxContentWidth),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: r.pageScrollPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EntranceAnimation(
                index: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.settingsTitle,
                      style: ClayText.headline.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: ClaySpace.s4),
                    Text(
                      AppStrings.settingsSubtitle,
                      style: ClayText.caption.copyWith(color: c.secondaryText),
                    ),
                  ],
                ),
              ),
              SizedBox(height: r.sectionGap),
              EntranceAnimation(
                index: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(AppStrings.playPreferencesLabel),
                    const SizedBox(height: ClaySpace.s10),
                    _SettingLanguageCard(
                      currentLanguage: settings.language,
                      onChanged: settings.setLanguage,
                    ),
                    const SizedBox(height: ClaySpace.s12),
                    _SettingSwitchCard(
                      sphereColor: ClayColors.skyDeep,
                      icon: Icons.vibration_rounded,
                      title: AppStrings.hapticsTitle,
                      subtitle: AppStrings.hapticsSubtitle,
                      value: settings.hapticsEnabled,
                      onChanged: settings.setHapticsEnabled,
                      semanticLabel: AppStrings.hapticsSemanticLabel,
                    ),
                    const SizedBox(height: ClaySpace.s12),
                    _SettingSwitchCard(
                      sphereColor: ClayColors.mintDeep,
                      icon: Icons.volume_up_rounded,
                      title: AppStrings.soundTitle,
                      subtitle: AppStrings.soundSubtitle,
                      value: settings.soundEnabled,
                      onChanged: settings.setSoundEnabled,
                      semanticLabel: AppStrings.soundSemanticLabel,
                    ),
                    const SizedBox(height: ClaySpace.s12),
                    _SettingSwitchCard(
                      sphereColor: ClayColors.lavenderDeep,
                      icon: Icons.motion_photos_off_rounded,
                      title: AppStrings.reduceMotionTitle,
                      subtitle: AppStrings.reduceMotionSubtitle,
                      value: settings.reduceMotion,
                      onChanged: settings.setReduceMotion,
                      semanticLabel: AppStrings.reduceMotionSemanticLabel,
                    ),
                  ],
                ),
              ),
              SizedBox(height: r.sectionGap),
              EntranceAnimation(
                index: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(AppStrings.aboutAppLabel),
                    const SizedBox(height: ClaySpace.s10),
                    ClayPressable(
                      onTap: () => _showResetDialog(context),
                      semanticLabel: AppStrings.resetCustomDataSemanticLabel,
                      builder: (context, pressed) {
                        return ClaySurface(
                          color: c.surface,
                          radius: ClayRadius.md,
                          pressed: pressed,
                          padding: const EdgeInsets.symmetric(
                            horizontal: ClaySpace.s16,
                            vertical: ClaySpace.s12,
                          ),
                          child: Row(
                            children: [
                              ExcludeSemantics(
                                child: ClaySphere(
                                  diameter: r.bannerSphereSize,
                                  color: ClayColors.coralDeep,
                                  icon: Icons.restart_alt_rounded,
                                  iconColor: ClayColors.white,
                                  iconSize: r.bannerIconSize,
                                  pressed: pressed,
                                ),
                              ),
                              const SizedBox(width: ClaySpace.s14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppStrings.resetCustomDataTitle,
                                      style: ClayText.cardTitle.copyWith(
                                        color: c.ink,
                                      ),
                                    ),
                                    const SizedBox(height: ClaySpace.s4),
                                    Text(
                                      AppStrings.resetCustomDataSubtitle,
                                      style: ClayText.caption.copyWith(
                                        color: c.secondaryText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: ClaySpace.s8),
                              const ExcludeSemantics(
                                child: Icon(
                                  Icons.chevron_right_rounded,
                                  color: ClayColors.navy,
                                  size: 22,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: ClaySpace.s12),
                    ClaySurface(
                      color: c.surface,
                      radius: ClayRadius.md,
                      padding: const EdgeInsets.symmetric(
                        horizontal: ClaySpace.s16,
                        vertical: ClaySpace.s12,
                      ),
                      child: Row(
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
                          const SizedBox(width: ClaySpace.s14),
                          Expanded(
                            child: Text(
                              AppStrings.appName,
                              style: ClayText.cardTitle.copyWith(
                                color: c.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: ClaySpace.s8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: ClaySpace.s10,
                              vertical: ClaySpace.s4,
                            ),
                            decoration: BoxDecoration(
                              color: c.well,
                              borderRadius: BorderRadius.circular(
                                ClayRadius.pill,
                              ),
                            ),
                            child: Text(
                              AppStrings.appVersionBadge,
                              style: ClayText.badge.copyWith(color: c.ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingLanguageCard extends StatelessWidget {
  const _SettingLanguageCard({
    required this.currentLanguage,
    required this.onChanged,
  });

  final AppLanguage currentLanguage;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final r = ClayResponsive.of(context);

    return ClaySurface(
      color: c.surface,
      radius: ClayRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: ClaySpace.s16,
        vertical: ClaySpace.s12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: ClaySphere(
                  diameter: r.bannerSphereSize,
                  color: ClayColors.amberDeep,
                  icon: Icons.language_rounded,
                  iconColor: ClayColors.white,
                  iconSize: r.bannerIconSize,
                ),
              ),
              const SizedBox(width: ClaySpace.s14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.languageTitle,
                      style: ClayText.cardTitle.copyWith(color: c.ink),
                    ),
                    const SizedBox(height: ClaySpace.s4),
                    Text(
                      AppStrings.languageSubtitle,
                      style: ClayText.caption.copyWith(color: c.secondaryText),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: ClaySpace.s12),
          Container(
            padding: const EdgeInsets.all(ClaySpace.s4),
            decoration: BoxDecoration(
              color: c.well,
              borderRadius: BorderRadius.circular(ClayRadius.md),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _SettingsLanguageOption(
                    key: const ValueKey('settings_lang_id'),
                    language: AppLanguage.id,
                    label: AppStrings.languageIndLabel,
                    selected: currentLanguage == AppLanguage.id,
                    onTap: () => onChanged(AppLanguage.id),
                  ),
                ),
                const SizedBox(width: ClaySpace.s8),
                Expanded(
                  child: _SettingsLanguageOption(
                    key: const ValueKey('settings_lang_en'),
                    language: AppLanguage.en,
                    label: AppStrings.languageEngLabel,
                    selected: currentLanguage == AppLanguage.en,
                    onTap: () => onChanged(AppLanguage.en),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsLanguageOption extends StatelessWidget {
  const _SettingsLanguageOption({
    super.key,
    required this.language,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;

    return Semantics(
      selected: selected,
      child: ClayPressable(
        onTap: onTap,
        semanticLabel: AppStrings.selectLanguageSemanticLabel(language),
        builder: (context, pressed) {
          return ClaySurface(
            color: selected ? ClayColors.primary : c.surface,
            shadowColor: selected ? ClayColors.amberDeep : null,
            radius: ClayRadius.sm,
            pressed: pressed,
            padding: const EdgeInsets.symmetric(
              horizontal: ClaySpace.s10,
              vertical: ClaySpace.s10,
            ),
            child: Center(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ClayText.button.copyWith(
                  color: selected ? ClayColors.navy : c.secondaryText,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SettingSwitchCard extends StatelessWidget {
  const _SettingSwitchCard({
    required this.sphereColor,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.semanticLabel,
  });

  final Color sphereColor;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.clay;
    final r = ClayResponsive.of(context);

    return ClaySurface(
      color: c.surface,
      radius: ClayRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: ClaySpace.s16,
        vertical: ClaySpace.s12,
      ),
      child: Row(
        children: [
          ExcludeSemantics(
            child: ClaySphere(
              diameter: r.bannerSphereSize,
              color: sphereColor,
              icon: icon,
              iconColor: ClayColors.white,
              iconSize: r.bannerIconSize,
            ),
          ),
          const SizedBox(width: ClaySpace.s14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: ClayText.cardTitle.copyWith(color: c.ink),
                ),
                const SizedBox(height: ClaySpace.s4),
                Text(
                  subtitle,
                  style: ClayText.caption.copyWith(color: c.secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(width: ClaySpace.s8),
          ClaySwitch(
            value: value,
            onChanged: onChanged,
            semanticLabel: semanticLabel,
          ),
        ],
      ),
    );
  }
}
