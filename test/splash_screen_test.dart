import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
import 'package:play_it_app/core/strings/app_strings.dart';

void main() {
  group('SplashScreen Tests', () {
    testWidgets(
      'Shows loading progress first, then reveals PLAY button and navigates to Home',
      (tester) async {
        await tester.pumpWidget(
          const PlayItApp(initialRoute: AppRoutes.splash),
        );

        // Immediately after mount, loading bar is shown and PLAY button is hidden
        expect(find.byKey(const ValueKey('splash_loading_bar')), findsOneWidget);
        expect(find.text('PLAY'), findsNothing);

        // Step through async asset preload batches and minimum loading duration
        for (var i = 0; i < 30; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }

        // PLAY button should now be visible
        expect(find.text('PLAY'), findsOneWidget);

        // Tapping PLAY navigates to HomeScreen
        await tester.tap(find.text('PLAY'));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.appName), findsOneWidget);
      },
    );
  });
}
