import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/strings/app_locale.dart';
import 'package:play_it_app/core/strings/app_strings.dart';
import 'package:play_it_app/core/strings/barricade_strings.dart';
import 'package:play_it_app/core/strings/hand_slap_strings.dart';
import 'package:play_it_app/core/strings/impostor_strings.dart';
import 'package:play_it_app/core/strings/ludo_strings.dart';
import 'package:play_it_app/core/strings/spin_wheel_strings.dart';
import 'package:play_it_app/core/strings/tod_strings.dart';
import 'package:play_it_app/features/home/widgets/clay_bottom_dock.dart';
import 'package:play_it_app/features/impostor/data/default_word_pairs.dart';
import 'package:play_it_app/features/impostor/data/word_bank_repository.dart';
import 'package:play_it_app/features/impostor/providers/word_bank_controller.dart';
import 'package:play_it_app/features/ludo/models/ludo_models.dart';
import 'package:play_it_app/features/settings/data/settings_repository.dart';
import 'package:play_it_app/features/settings/providers/settings_controller.dart';
import 'package:play_it_app/features/spin_wheel/data/default_spin_wheel_presets.dart';
import 'package:play_it_app/features/spin_wheel/data/spin_wheel_repository.dart';
import 'package:play_it_app/features/spin_wheel/providers/spin_wheel_controller.dart';
import 'package:play_it_app/features/tod/data/default_tod_prompts.dart';
import 'package:play_it_app/features/tod/data/tod_bank_repository.dart';
import 'package:play_it_app/features/tod/models/tod_card.dart';
import 'package:play_it_app/features/tod/providers/tod_bank_controller.dart';

void main() {
  setUp(() {
    WordBankRepository.setMockInitialValues({});
    TodBankRepository.setMockInitialValues({});
    SpinWheelRepository.setMockInitialValues({});
    SettingsRepository.setMockInitialValues({});
    AppLocale.setSystemLocaleOverrideForTest(null);
  });

  tearDown(() {
    WordBankRepository.setMockInitialValues();
    TodBankRepository.setMockInitialValues();
    SpinWheelRepository.setMockInitialValues();
    SettingsRepository.setMockInitialValues();
    AppLocale.setSystemLocaleOverrideForTest(null);
  });

  group('Device Locale Auto-Detection & Persistence', () {
    test('Maps Indonesian locales (id, in) to ID and other locales to EN', () {
      expect(
        AppLanguage.fromSystemLocale(const Locale('id', 'ID')),
        equals(AppLanguage.id),
      );
      expect(
        AppLanguage.fromSystemLocale(const Locale('in', 'ID')),
        equals(AppLanguage.id),
      );
      expect(
        AppLanguage.fromSystemLocale(const Locale('en', 'US')),
        equals(AppLanguage.en),
      );
      expect(
        AppLanguage.fromSystemLocale(const Locale('ja', 'JP')),
        equals(AppLanguage.en),
      );
    });

    test('SettingsController follows device locale until manually overridden and persisted', () async {
      final idDeviceSettings = SettingsController(
        systemLocale: const Locale('id', 'ID'),
      );
      await idDeviceSettings.load();
      expect(idDeviceSettings.language, equals(AppLanguage.id));
      expect(AppStrings.chooseGame, equals('Pilih permainan'));

      // User manually switches to English -> saved to repository
      await idDeviceSettings.setLanguage(AppLanguage.en);
      expect(idDeviceSettings.language, equals(AppLanguage.en));
      expect(AppStrings.chooseGame, equals('Choose a game'));

      // Fresh controller on an Indonesian device loads persisted English preference
      final reloaded = SettingsController(
        systemLocale: const Locale('id', 'ID'),
      );
      await reloaded.load();
      expect(reloaded.language, equals(AppLanguage.en));
      expect(reloaded.hasExplicitLanguage, isTrue);
    });
  });

  group('Bilingual Content Adaptation & Shared Custom Data', () {
    test('Default Impostor, ToD, and Spin Wheel content switches naturally while custom data stays shared', () async {
      AppLocale.setLanguage(AppLanguage.id);
      final wordBank = WordBankController();
      final todBank = TodBankController();
      final spinWheel = SpinWheelController();

      expect(wordBank.defaultPairs.first.first, equals('Kopi'));
      expect(todBank.defaultPrompts.length, equals(30));
      expect(spinWheel.selectedPreset.title, equals('Tantangan Pesta'));

      // Add custom items while in Indonesian mode
      expect(await wordBank.addPair('Kucing Oren', 'Kucing Hitam'), isNull);
      expect(
        await todBank.addPrompt(TodType.truth, 'Siapa teman terlucu di sini?'),
        isNull,
      );
      expect(await spinWheel.addCustomItem('Traktir boba 1 gelas'), isNull);

      // Switch to English mode
      AppLocale.setLanguage(AppLanguage.en);
      expect(wordBank.defaultPairs.first.first, equals('Coffee'));
      expect(
        wordBank.defaultPairs.any((p) => p.first == 'Burger' && p.second == 'Hotdog'),
        isTrue,
      );
      expect(
        todBank.drawPrompt(TodType.dare, TodDifficulty.easy).text,
        isNot(contains('pantun')),
      );
      spinWheel.selectPreset('party');
      expect(spinWheel.selectedPreset.title, equals('Party Penalties'));
      expect(
        spinWheel.activeItems.first.text,
        equals('3 silly wishes for the winner'),
      );

      // Custom user items remain intact and shared across both languages
      expect(wordBank.customPairs.single.first, equals('Kucing Oren'));
      expect(
        todBank.customPrompts.single.text,
        equals('Siapa teman terlucu di sini?'),
      );
      expect(
        spinWheel.customItems.single.text,
        equals('Traktir boba 1 gelas'),
      );
    });

    test('All game string modules and default content contain zero emojis in both ID and EN', () {
      final emojiRegex = RegExp(
        r'[\u{1F300}-\u{1F9FF}'
        r'\u{1FA00}-\u{1FAFF}'
        r'\u{2600}-\u{26FF}'
        r'\u{2700}-\u{27BF}'
        r'\u{1F600}-\u{1F64F}'
        r'\u{1F680}-\u{1F6FF}'
        r'\u{1F1E0}-\u{1F1FF}'
        r'\u{25CF}'
        r']',
        unicode: true,
      );

      for (final pair in [...defaultWordPairsId, ...defaultWordPairsEn]) {
        expect(emojiRegex.hasMatch(pair.first), isFalse);
        expect(emojiRegex.hasMatch(pair.second), isFalse);
      }
      for (final card in [...defaultTodPromptsId, ...defaultTodPromptsEn]) {
        expect(emojiRegex.hasMatch(card.text), isFalse);
      }

      for (final lang in AppLanguage.values) {
        AppLocale.setLanguage(lang);
        for (final preset in defaultSpinWheelPresets) {
          expect(emojiRegex.hasMatch(preset.title), isFalse);
          expect(emojiRegex.hasMatch(preset.subtitle), isFalse);
          for (final item in preset.items) {
            expect(emojiRegex.hasMatch(item.text), isFalse);
          }
        }
      }

      AppLocale.setLanguage(AppLanguage.en);
      expect(LudoColor.red.label, equals('Red'));
      expect(LudoColor.red.displayInitial, equals('R'));
      expect(LudoColor.red.symbolPrefix, equals('M'));
      expect(BarricadeStrings.rotateWallButton, equals('Rotate'));
      expect(HandSlapStrings.grabNowHint, equals('GRAB NOW!'));
      expect(ImpostorStrings.showWordButton, equals('Reveal Word'));
      expect(TodStrings.packEasyTitle, equals('Chill Pack'));
      expect(SpinWheelStrings.spinButtonLabel, equals('Spin the Wheel'));
      expect(LudoStrings.rollDiceButton, equals('Roll Dice'));
    });
  });

  group('UI Language Switchers (Home Header & Settings Page)', () {
    testWidgets(
      'Quick toggle in HomeHeader and selector in SettingsPage live-switch all 3 tabs without overflow at 320dp 1.3x',
      (tester) async {
        tester.view.physicalSize = const Size(320 * 2, 640 * 2);
        tester.view.devicePixelRatio = 2.0;
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        addTearDown(() {
          tester.view.reset();
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        });

        final settings = SettingsController(
          systemLocale: const Locale('id', 'ID'),
        );

        await tester.pumpWidget(PlayItApp(settingsController: settings));
        await tester.pumpAndSettle();

        // Starts in Indonesian
        expect(find.text('PILIH PERMAINAN'), findsOneWidget);
        expect(find.text('Tantangan'), findsOneWidget);

        // Tap EN in HomeHeader quick toggle -> instantly switches to English
        await tester.tap(find.byKey(const ValueKey('home_lang_en')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(settings.language, equals(AppLanguage.en));
        expect(find.text('CHOOSE A GAME'), findsOneWidget);
        expect(find.text('Challenges'), findsOneWidget);
        expect(find.text('2-4 players'), findsNWidgets(3));

        // Navigate to Word Bank Hub tab -> rendered in English without overflow
        await tester.tap(
          find.descendant(
            of: find.byType(ClayBottomDock),
            matching: find.byIcon(Icons.menu_book_rounded),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Impostor Word Bank'), findsOneWidget);
        expect(find.text('ToD Card Bank'), findsOneWidget);

        // Navigate to Settings tab -> rendered in English, switch back to Bahasa Indonesia
        await tester.tap(
          find.descendant(
            of: find.byType(ClayBottomDock),
            matching: find.byIcon(Icons.settings_rounded),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('App language'), findsOneWidget);

        final idOption = find.byKey(const ValueKey('settings_lang_id'));
        await tester.ensureVisible(idOption);
        await tester.tap(idOption);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(settings.language, equals(AppLanguage.id));
        expect(find.text('Pengaturan'), findsOneWidget);
        expect(find.text('Bahasa aplikasi'), findsOneWidget);
      },
    );
  });
}
