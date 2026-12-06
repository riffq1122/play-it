import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'core/routes/app_routes.dart';
import 'features/impostor/providers/word_bank_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final wordBankController = WordBankController();
  await wordBankController.load();
  runApp(
    PlayItApp(
      wordBankController: wordBankController,
      initialRoute: AppRoutes.splash,
    ),
  );
}
