import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_routes.dart';
import 'core/strings/app_strings.dart';
import 'features/home/home_screen.dart';
import 'features/impostor/providers/impostor_game_controller.dart';
import 'features/impostor/providers/word_bank_controller.dart';
import 'features/tod/providers/tod_bank_controller.dart';
import 'theme/app_theme.dart';

class PlayItApp extends StatelessWidget {
  const PlayItApp({
    super.key,
    this.wordBankController,
    this.gameController,
    this.todBankController,
    this.initialRoute = AppRoutes.home,
  });

  final WordBankController? wordBankController;
  final ImpostorGameController? gameController;
  final TodBankController? todBankController;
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
