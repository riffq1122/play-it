import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_routes.dart';
import 'core/strings/app_strings.dart';
import 'features/hand_slap/controllers/hand_slap_controller.dart';
import 'features/home/home_screen.dart';
import 'features/impostor/providers/impostor_game_controller.dart';
import 'features/impostor/providers/word_bank_controller.dart';
import 'features/ludo/providers/ludo_controller.dart';
import 'features/tod/providers/tod_bank_controller.dart';
import 'theme/app_theme.dart';

class PlayItApp extends StatelessWidget {
  const PlayItApp({
    super.key,
    this.wordBankController,
    this.gameController,
    this.todBankController,
    this.handSlapController,
    this.ludoController,
    this.initialRoute = AppRoutes.home,
  });

  final WordBankController? wordBankController;
  final ImpostorGameController? gameController;
  final TodBankController? todBankController;
  final HandSlapController? handSlapController;
  final LudoController? ludoController;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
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
        if (ludoController != null)
          ChangeNotifierProvider<LudoController>.value(
            value: ludoController!,
          )
        else
          ChangeNotifierProvider<LudoController>(
            create: (_) => LudoController(),
          ),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        themeMode: ThemeMode.light,
        initialRoute: initialRoute,
        onGenerateRoute: (settings) =>
            AppRoutes.onGenerateRoute(settings, const HomeScreen()),
      ),
    );
  }
}
