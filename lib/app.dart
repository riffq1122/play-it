import 'package:flutter/material.dart';

import 'core/routes/app_routes.dart';
import 'core/strings/app_strings.dart';
import 'features/home/home_screen.dart';
import 'theme/app_theme.dart';

class PlayItApp extends StatelessWidget {
  const PlayItApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      themeMode: ThemeMode.light,
      initialRoute: AppRoutes.home,
      onGenerateRoute: (settings) =>
          AppRoutes.onGenerateRoute(settings, const HomeScreen()),
    );
  }
}
