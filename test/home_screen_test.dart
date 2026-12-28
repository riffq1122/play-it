import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/strings/app_locale.dart';
import 'package:play_it_app/core/strings/app_strings.dart';
import 'package:play_it_app/core/strings/tod_strings.dart';
import 'package:play_it_app/features/home/game_card.dart';
import 'package:play_it_app/features/home/home_header.dart';
import 'package:play_it_app/features/home/pages/word_bank_hub_page.dart';
import 'package:play_it_app/features/home/widgets/clay_bottom_dock.dart';
import 'package:play_it_app/features/home/widgets/game_card_illustration.dart';
import 'package:play_it_app/features/impostor/data/word_bank_repository.dart';
import 'package:play_it_app/features/impostor/models/word_pair.dart';
import 'package:play_it_app/features/impostor/providers/word_bank_controller.dart';
import 'package:play_it_app/features/impostor/screens/word_bank_screen.dart';
import 'package:play_it_app/features/settings/data/settings_repository.dart';
import 'package:play_it_app/features/settings/providers/settings_controller.dart';
import 'package:play_it_app/features/settings/screens/settings_page.dart';
import 'package:play_it_app/features/spin_wheel/data/spin_wheel_repository.dart';
import 'package:play_it_app/features/tod/data/tod_bank_repository.dart';
import 'package:play_it_app/features/tod/models/tod_card.dart';
import 'package:play_it_app/features/tod/providers/tod_bank_controller.dart';
import 'package:play_it_app/features/tod/screens/tod_bank_screen.dart';
import 'package:play_it_app/widgets/clay/clay_sphere.dart';
import 'package:play_it_app/widgets/clay/clay_switch.dart';

void main() {
  setUp(() {
    AppLocale.setSystemLocaleOverrideForTest(() => const Locale('id', 'ID'));
    AppLocale.syncWithSystemLocale();
    WordBankRepository.setMockInitialValues({});
    TodBankRepository.setMockInitialValues({});
    SpinWheelRepository.setMockInitialValues({});
    SettingsRepository.setMockInitialValues({});
  });

  tearDown(() {
    AppLocale.setSystemLocaleOverrideForTest(null);
    WordBankRepository.setMockInitialValues();
    TodBankRepository.setMockInitialValues();
    SpinWheelRepository.setMockInitialValues();
    SettingsRepository.setMockInitialValues();
  });

  group('HomeScreen & 3-Page Shell Tests', () {
    testWidgets(
      'Boots on Beranda, renders expected content, removes old hero/drawer, and dock is icon-only',
      (tester) async {
        await tester.pumpWidget(const PlayItApp());
        await tester.pumpAndSettle();

        // Boots on center Beranda tab (index 1)
        final pageView = tester.widget<PageView>(find.byType(PageView));
        expect(pageView.controller?.page?.round(), 1);
        expect(find.byType(HomeHeader), findsOneWidget);
        expect(find.byType(WordBankHubPage), findsNothing);
        expect(find.byType(SettingsPage), findsNothing);

        // Header & Beranda sections
        expect(find.text(AppStrings.appName), findsOneWidget);
        expect(find.text(AppStrings.chooseGame.toUpperCase()), findsOneWidget);
        expect(find.text(AppStrings.ludo), findsOneWidget);
        expect(find.text(AppStrings.barricade), findsOneWidget);
        expect(find.text(AppStrings.handSlap), findsOneWidget);
        expect(find.text(AppStrings.impostor), findsOneWidget);
        expect(find.byType(GameCardIllustration), findsNWidgets(4));
        expect(
          find.descendant(
            of: find.byType(GameGrid),
            matching: find.byType(ClaySphere),
          ),
          findsNothing,
        );
        expect(find.text(AppStrings.challenges), findsOneWidget);
        expect(find.text(AppStrings.spinWheel), findsOneWidget);
        expect(find.text(AppStrings.truthOrDare), findsOneWidget);

        // Removed elements are completely absent
        expect(find.text(AppStrings.appSubtitle), findsNothing);
        expect(find.text('Clay Party Edition'), findsNothing);
        expect(find.text(AppStrings.featuredBadge), findsNothing);
        expect(find.text(AppStrings.featuredTitle), findsNothing);
        expect(find.text(AppStrings.playNow), findsNothing);
        expect(
          find.bySemanticsLabel(AppStrings.openMenuSemanticLabel),
          findsNothing,
        );
        expect(find.text(AppStrings.statusBadge), findsNothing);
        expect(find.byType(Drawer), findsNothing);

        // ClayBottomDock renders 3 icon-only buttons and zero Text widgets
        final dockFinder = find.byType(ClayBottomDock);
        expect(dockFinder, findsOneWidget);
        expect(
          find.descendant(
            of: dockFinder,
            matching: find.byIcon(Icons.menu_book_rounded),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: dockFinder,
            matching: find.byIcon(Icons.home_rounded),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: dockFinder,
            matching: find.byIcon(Icons.settings_rounded),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: dockFinder, matching: find.byType(Text)),
          findsNothing,
        );
      },
    );

    testWidgets(
      'Swiping and dock navigation work across all 3 tabs with zero "Clay Party Edition"',
      (tester) async {
        await tester.pumpWidget(const PlayItApp());
        await tester.pumpAndSettle();

        // Swipe right from Beranda (1) -> Bank Kata (0)
        await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
        await tester.pumpAndSettle();

        expect(find.byType(WordBankHubPage), findsOneWidget);
        expect(find.text(AppStrings.bankHubTitle), findsOneWidget);
        expect(find.text(AppStrings.wordBankTitle), findsOneWidget);
        expect(find.text(TodStrings.todBankMenuTitle), findsOneWidget);
        expect(find.text(AppStrings.localNoteTitle), findsOneWidget);
        expect(find.text('Clay Party Edition'), findsNothing);

        // Tap Bank Kata Impostor -> navigates to WordBankScreen and pops back
        await tester.ensureVisible(find.text(AppStrings.wordBankTitle));
        await tester.tap(find.text(AppStrings.wordBankTitle));
        await tester.pumpAndSettle();
        expect(find.byType(WordBankScreen), findsOneWidget);

        Navigator.of(tester.element(find.byType(WordBankScreen))).pop();
        await tester.pumpAndSettle();
        expect(find.byType(WordBankHubPage), findsOneWidget);

        // Tap Bank Kartu ToD -> navigates to TodBankScreen and pops back
        await tester.ensureVisible(find.text(TodStrings.todBankMenuTitle));
        await tester.tap(find.text(TodStrings.todBankMenuTitle));
        await tester.pumpAndSettle();
        expect(find.byType(TodBankScreen), findsOneWidget);

        Navigator.of(tester.element(find.byType(TodBankScreen))).pop();
        await tester.pumpAndSettle();
        expect(find.byType(WordBankHubPage), findsOneWidget);

        // Swipe left twice from Bank Kata (0) -> Beranda (1) -> Pengaturan (2)
        await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
        await tester.pumpAndSettle();
        expect(find.byType(HomeHeader), findsOneWidget);

        await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
        await tester.pumpAndSettle();

        expect(find.byType(SettingsPage), findsOneWidget);
        expect(find.text(AppStrings.settingsTitle), findsOneWidget);
        expect(find.text(AppStrings.hapticsTitle), findsOneWidget);
        expect(find.text(AppStrings.soundTitle), findsOneWidget);
        expect(find.text(AppStrings.reduceMotionTitle), findsOneWidget);
        expect(find.text(AppStrings.resetCustomDataTitle), findsOneWidget);
        expect(find.text(AppStrings.appVersionBadge), findsOneWidget);
        expect(find.text('Clay Party Edition'), findsNothing);

        // Dock icon navigation: tap Beranda icon -> Bank Kata icon -> Pengaturan icon
        final dockFinder = find.byType(ClayBottomDock);
        await tester.tap(
          find.descendant(
            of: dockFinder,
            matching: find.byIcon(Icons.home_rounded),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(HomeHeader), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: dockFinder,
            matching: find.byIcon(Icons.menu_book_rounded),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(WordBankHubPage), findsOneWidget);

        await tester.tap(
          find.descendant(
            of: dockFinder,
            matching: find.byIcon(Icons.settings_rounded),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SettingsPage), findsOneWidget);
      },
    );

    testWidgets(
      'Settings switches update SettingsController and Reset clears custom Impostor & ToD data',
      (tester) async {
        final settingsController = SettingsController();
        final wordBankController = WordBankController(
          initialCustomPairs: const [
            WordPair(first: 'Kopi', second: 'Teh', isCustom: true),
          ],
        );
        final todBankController = TodBankController(
          initialCustomPrompts: const [
            TodPrompt(
              type: TodType.truth,
              text: 'Apa makanan favoritmu?',
              isCustom: true,
            ),
          ],
        );

        await tester.pumpWidget(
          PlayItApp(
            settingsController: settingsController,
            wordBankController: wordBankController,
            todBankController: todBankController,
          ),
        );
        await tester.pumpAndSettle();

        // Navigate to Pengaturan via dock icon
        await tester.tap(
          find.descendant(
            of: find.byType(ClayBottomDock),
            matching: find.byIcon(Icons.settings_rounded),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SettingsPage), findsOneWidget);

        // Toggle all 3 switches and verify SettingsController updates
        expect(settingsController.hapticsEnabled, isTrue);
        expect(settingsController.soundEnabled, isTrue);
        expect(settingsController.reduceMotion, isFalse);

        final hapticsSwitch = find.byType(ClaySwitch).at(0);
        await tester.ensureVisible(hapticsSwitch);
        await tester.tap(hapticsSwitch);
        await tester.pumpAndSettle();
        expect(settingsController.hapticsEnabled, isFalse);

        final soundSwitch = find.byType(ClaySwitch).at(1);
        await tester.ensureVisible(soundSwitch);
        await tester.tap(soundSwitch);
        await tester.pumpAndSettle();
        expect(settingsController.soundEnabled, isFalse);

        final motionSwitch = find.byType(ClaySwitch).at(2);
        await tester.ensureVisible(motionSwitch);
        await tester.tap(motionSwitch);
        await tester.pumpAndSettle();
        expect(settingsController.reduceMotion, isTrue);

        // Open Reset dialog, verify cancel preserves data, confirm clears data
        final resetButton = find.text(AppStrings.resetCustomDataTitle);
        await tester.ensureVisible(resetButton);
        await tester.tap(resetButton);
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.resetDialogTitle), findsOneWidget);
        expect(find.text(AppStrings.resetDialogMessage), findsOneWidget);

        await tester.tap(find.text(AppStrings.resetCancelButton));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.resetDialogTitle), findsNothing);
        expect(wordBankController.customPairs, hasLength(1));
        expect(todBankController.customPrompts, hasLength(1));

        await tester.tap(resetButton);
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.resetConfirmButton));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.resetDialogTitle), findsNothing);
        expect(wordBankController.customPairs, isEmpty);
        expect(todBankController.customPrompts, isEmpty);
        expect(find.text(AppStrings.resetSuccessSnackbar), findsOneWidget);
      },
    );

    testWidgets(
      'Tapping Ludo navigates to Ludo setup screen and pops back',
      (tester) async {
        await tester.pumpWidget(const PlayItApp());
        await tester.pumpAndSettle();

        final ludoFinder = find.widgetWithText(GameCard, AppStrings.ludo);
        expect(ludoFinder, findsOneWidget);

        await tester.ensureVisible(ludoFinder);
        await tester.pumpAndSettle();
        await tester.tap(ludoFinder);
        await tester.pumpAndSettle();

        // Ludo Setup screen should be visible
        expect(find.text('Mulai Permainan'), findsOneWidget);

        // Tapping back button pops back to home
        await tester.tap(find.bySemanticsLabel('Kembali'));
        await tester.pumpAndSettle();

        expect(find.text(AppStrings.appName), findsOneWidget);
      },
    );

    testWidgets(
      'Tapping Impostor card navigates to Impostor Setup screen',
      (tester) async {
        await tester.pumpWidget(const PlayItApp());
        await tester.pumpAndSettle();

        final impostorFinder = find.widgetWithText(
          GameCard,
          AppStrings.impostor,
        );
        expect(impostorFinder, findsOneWidget);

        await tester.ensureVisible(impostorFinder);
        await tester.pumpAndSettle();
        await tester.tap(impostorFinder);
        await tester.pumpAndSettle();

        expect(find.text('Mulai Game'), findsOneWidget);
      },
    );

    testWidgets(
      'All 4 GameCards have strictly uniform dimensions across 320dp, 360dp, and 420dp and scale up',
      (tester) async {
        addTearDown(tester.view.reset);

        Future<Size> measureCardSizeAtWidth(double width) async {
          tester.view.physicalSize = Size(width * 2, 900 * 2);
          tester.view.devicePixelRatio = 2.0;

          await tester.pumpWidget(PlayItApp(key: ValueKey(width)));
          await tester.pumpAndSettle();

          final cards = tester
              .widgetList<GameCard>(find.byType(GameCard))
              .toList();
          expect(cards, hasLength(4));

          final size0 = tester.getSize(find.byType(GameCard).at(0));
          final size1 = tester.getSize(find.byType(GameCard).at(1));
          final size2 = tester.getSize(find.byType(GameCard).at(2));
          final size3 = tester.getSize(find.byType(GameCard).at(3));

          expect(size0, equals(size1));
          expect(size0, equals(size2));
          expect(size0, equals(size3));

          return size0;
        }

        final size320 = await measureCardSizeAtWidth(320);
        final size360 = await measureCardSizeAtWidth(360);
        final size420 = await measureCardSizeAtWidth(420);

        expect(size360.width, greaterThan(size320.width));
        expect(size360.height, greaterThan(size320.height));
        expect(size420.width, greaterThan(size360.width));
        expect(size420.height, greaterThan(size360.height));
      },
    );

    testWidgets(
      'Multi-screen Android overflow matrix passes across all 3 tabs',
      (tester) async {
        addTearDown(() {
          tester.view.reset();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });

        const matrix = <({double width, double height, double textScale})>[
          (width: 320, height: 568, textScale: 1.3),
          (width: 360, height: 640, textScale: 1.0),
          (width: 393, height: 851, textScale: 1.0),
          (width: 412, height: 915, textScale: 1.2),
          (width: 480, height: 1000, textScale: 1.0),
        ];

        for (final entry in matrix) {
          tester.view.physicalSize = Size(entry.width * 2, entry.height * 2);
          tester.view.devicePixelRatio = 2.0;
          tester.platformDispatcher.textScaleFactorTestValue = entry.textScale;

          await tester.pumpWidget(
            PlayItApp(
              key: ValueKey('${entry.width}x${entry.height}@${entry.textScale}'),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason:
                'Beranda overflow at ${entry.width}x${entry.height} (${entry.textScale}x)',
          );

          // Bank Kata tab
          await tester.tap(
            find.descendant(
              of: find.byType(ClayBottomDock),
              matching: find.byIcon(Icons.menu_book_rounded),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(WordBankHubPage), findsOneWidget);
          expect(
            tester.takeException(),
            isNull,
            reason:
                'Bank Kata overflow at ${entry.width}x${entry.height} (${entry.textScale}x)',
          );

          // Pengaturan tab
          await tester.tap(
            find.descendant(
              of: find.byType(ClayBottomDock),
              matching: find.byIcon(Icons.settings_rounded),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(SettingsPage), findsOneWidget);
          expect(
            tester.takeException(),
            isNull,
            reason:
                'Pengaturan overflow at ${entry.width}x${entry.height} (${entry.textScale}x)',
          );
        }
      },
    );
  });
}
