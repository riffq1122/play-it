import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/strings/app_strings.dart';
import 'package:play_it_app/features/home/game_card.dart';

void main() {
  group('HomeScreen Tests', () {
    testWidgets('Renders all required sections and texts properly', (
      tester,
    ) async {
      await tester.pumpWidget(const PlayItApp());
      await tester.pumpAndSettle();

      // 1. Header
      expect(find.text(AppStrings.appName), findsOneWidget);
      expect(find.text(AppStrings.appSubtitle), findsOneWidget);
      expect(find.text(AppStrings.statusBadge), findsNothing);

      // 2. Featured Hero Ludo
      expect(find.text(AppStrings.featuredBadge), findsOneWidget);
      expect(find.text(AppStrings.featuredTitle), findsOneWidget);
      expect(find.text(AppStrings.playNow), findsOneWidget);

      // 3. Section Pilih Permainan & 4 Games
      expect(find.text(AppStrings.chooseGame.toUpperCase()), findsOneWidget);
      expect(find.text(AppStrings.ludo), findsOneWidget);
      expect(find.text(AppStrings.barricade), findsOneWidget);
      expect(find.text(AppStrings.handSlap), findsOneWidget);
      expect(find.text(AppStrings.impostor), findsOneWidget);

      // 4. Section Tantangan & 2 Challenges
      expect(find.text(AppStrings.challenges), findsOneWidget);
      expect(find.text(AppStrings.spinWheel), findsOneWidget);
      expect(find.text(AppStrings.truthOrDare), findsOneWidget);

      // 5. Section Bank kata is no longer in the Home body (moved to Drawer)
      expect(find.text(AppStrings.wordBankSection), findsNothing);
    });

    testWidgets(
      'Tapping "Main sekarang" navigates to Ludo placeholder screen',
      (tester) async {
        await tester.pumpWidget(const PlayItApp());
        await tester.pumpAndSettle();

        await tester.tap(find.text(AppStrings.playNow));
        await tester.pumpAndSettle();

        // Placeholder screen should be visible
        expect(find.text(AppStrings.comingSoon), findsOneWidget);
        expect(find.text(AppStrings.backToHome), findsOneWidget);

        // Tapping back button pops back to home
        await tester.tap(find.text(AppStrings.backToHome));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.appName), findsOneWidget);
      },
    );

    testWidgets('Tapping Impostor card navigates to Impostor Setup screen', (
      tester,
    ) async {
      await tester.pumpWidget(const PlayItApp());
      await tester.pumpAndSettle();

      final impostorFinder = find.widgetWithText(GameCard, AppStrings.impostor);
      expect(impostorFinder, findsOneWidget);

      await tester.ensureVisible(impostorFinder);   
      await tester.pumpAndSettle();

      await tester.tap(impostorFinder);
      await tester.pumpAndSettle();

      expect(find.text('Mulai Game'), findsOneWidget);
    });

    testWidgets(
      'Layout remains responsive without overflow at 320dp width with 1.3x font scale',
      (tester) async {
        tester.view.physicalSize = const Size(320 * 2, 800 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              textScaler: TextScaler.linear(1.3),
              size: Size(320, 800),
            ),
            child: const PlayItApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Should render without throwing layout overflow exception
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'All 4 GameCards have strictly uniform dimensions and adapt to screen width',
      (tester) async {
        // Test at 360dp width
        tester.view.physicalSize = const Size(360 * 2, 800 * 2);
        tester.view.devicePixelRatio = 2.0;
        addTearDown(() => tester.view.resetPhysicalSize());

        await tester.pumpWidget(const PlayItApp());
        await tester.pumpAndSettle();

        final cards360 = tester.widgetList<GameCard>(find.byType(GameCard)).toList();
        expect(cards360.length, 4);

        final size0 = tester.getSize(find.byType(GameCard).at(0));
        final size1 = tester.getSize(find.byType(GameCard).at(1));
        final size2 = tester.getSize(find.byType(GameCard).at(2));
        final size3 = tester.getSize(find.byType(GameCard).at(3));

        expect(size0, equals(size1));
        expect(size0, equals(size2));
        expect(size0, equals(size3));

        // Test at 420dp width - card size should scale up dynamically
        tester.view.physicalSize = const Size(420 * 2, 900 * 2);
        await tester.pumpWidget(const PlayItApp());
        await tester.pumpAndSettle();

        final sizeWide0 = tester.getSize(find.byType(GameCard).at(0));
        final sizeWide2 = tester.getSize(find.byType(GameCard).at(2));
        expect(sizeWide0, equals(sizeWide2));
        expect(sizeWide0.width, greaterThan(size0.width));
        expect(sizeWide0.height, greaterThan(size0.height));
      },
    );
  });
}
