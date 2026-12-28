import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_routes.dart';
import 'core/services/app_audio_service.dart';
import 'core/strings/app_strings.dart';
import 'features/hand_slap/controllers/hand_slap_controller.dart';
import 'features/home/home_screen.dart';
import 'features/impostor/providers/impostor_game_controller.dart';
import 'features/impostor/providers/word_bank_controller.dart';
import 'features/ludo/providers/ludo_controller.dart';
import 'features/settings/providers/settings_controller.dart';
import 'features/spin_wheel/providers/spin_wheel_controller.dart';
import 'features/tod/providers/tod_bank_controller.dart';
import 'theme/app_theme.dart';

class PlayItApp extends StatelessWidget {
  const PlayItApp({
    super.key,
    this.wordBankController,
    this.gameController,
    this.todBankController,
    this.handSlapController,
    this.spinWheelController,
    this.settingsController,
    this.audioService,
    this.ludoController,
    this.initialRoute = AppRoutes.home,
  });

  final WordBankController? wordBankController;
  final ImpostorGameController? gameController;
  final TodBankController? todBankController;
  final HandSlapController? handSlapController;
  final SpinWheelController? spinWheelController;
  final SettingsController? settingsController;
  final AppAudioService? audioService;
  final LudoController? ludoController;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    final effectiveAudio = audioService ?? AppAudioService.instance;

    return MultiProvider(
      providers: [
        if (wordBankController != null)
          ChangeNotifierProvider<WordBankController>.value(
            value: wordBankController!,
          )
        else
          ChangeNotifierProvider<WordBankController>(
            create: (_) => WordBankController()..load(),
          ),
        if (gameController != null)
          ChangeNotifierProvider<ImpostorGameController>.value(
            value: gameController!,
          )
        else
          ChangeNotifierProvider<ImpostorGameController>(
            create: (_) => ImpostorGameController(),
          ),
        if (todBankController != null)
          ChangeNotifierProvider<TodBankController>.value(
            value: todBankController!,
          )
        else
          ChangeNotifierProvider<TodBankController>(
            create: (_) => TodBankController()..load(),
          ),
        if (handSlapController != null)
          ChangeNotifierProvider<HandSlapController>.value(
            value: handSlapController!,
          )
        else
          ChangeNotifierProvider<HandSlapController>(
            create: (_) => HandSlapController(),
          ),
        if (spinWheelController != null)
          ChangeNotifierProvider<SpinWheelController>.value(
            value: spinWheelController!,
          )
        else
          ChangeNotifierProvider<SpinWheelController>(
            create: (_) => SpinWheelController()..load(),
          ),
        if (settingsController != null)
          ChangeNotifierProvider<SettingsController>.value(
            value: settingsController!,
          )
        else
          ChangeNotifierProvider<SettingsController>(
            create: (_) => SettingsController()..load(),
          ),
        if (ludoController != null)
          ChangeNotifierProvider<LudoController>.value(
            value: ludoController!,
          )
        else
          ChangeNotifierProvider<LudoController>(
            create: (_) => LudoController(),
          ),
      ],
      child: _AudioSettingsBridge(
        audioService: effectiveAudio,
        child: Consumer<SettingsController>(
          builder: (context, settings, _) {
            return MaterialApp(
              title: AppStrings.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              themeMode: ThemeMode.light,
              initialRoute: initialRoute,
              builder: (context, child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    disableAnimations:
                        MediaQuery.disableAnimationsOf(context) ||
                        settings.reduceMotion,
                  ),
                  child: child ?? const SizedBox.shrink(),
                );
              },
              onGenerateRoute: (routeSettings) =>
                  AppRoutes.onGenerateRoute(routeSettings, const HomeScreen()),
            );
          },
        ),
      ),
    );
  }
}

/// Menghubungkan `SettingsController.soundEnabled` ke [AppAudioService]
/// serta perubahan locale perangkat ke [SettingsController].
class _AudioSettingsBridge extends StatefulWidget {
  const _AudioSettingsBridge({
    required this.audioService,
    required this.child,
  });

  final AppAudioService audioService;
  final Widget child;

  @override
  State<_AudioSettingsBridge> createState() => _AudioSettingsBridgeState();
}

class _AudioSettingsBridgeState extends State<_AudioSettingsBridge>
    with WidgetsBindingObserver {
  SettingsController? _settings;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    final firstLocale = (locales != null && locales.isNotEmpty)
        ? locales.first
        : null;
    _settings?.handleSystemLocaleChanged(firstLocale);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Provider.of<SettingsController>(context, listen: false);
    if (!identical(_settings, next)) {
      _settings?.removeListener(_syncSoundSetting);
      _settings = next;
      _settings?.addListener(_syncSoundSetting);
      _syncSoundSetting();
    }
  }

  void _syncSoundSetting() {
    widget.audioService.setEnabled(_settings?.soundEnabled ?? true);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _settings?.removeListener(_syncSoundSetting);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
