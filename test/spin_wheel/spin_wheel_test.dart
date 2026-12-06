import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:play_it_app/app.dart';
import 'package:play_it_app/core/routes/app_routes.dart';
import 'package:play_it_app/core/strings/app_strings.dart';
import 'package:play_it_app/core/strings/spin_wheel_strings.dart';
import 'package:play_it_app/features/settings/data/settings_repository.dart';
import 'package:play_it_app/features/settings/providers/settings_controller.dart';
import 'package:play_it_app/features/spin_wheel/data/spin_wheel_repository.dart';
import 'package:play_it_app/features/spin_wheel/models/spin_wheel_models.dart';
import 'package:play_it_app/features/spin_wheel/providers/spin_wheel_controller.dart';
import 'package:play_it_app/features/spin_wheel/screens/spin_wheel_editor_screen.dart';
import 'package:play_it_app/features/spin_wheel/screens/spin_wheel_screen.dart';
import 'package:play_it_app/features/spin_wheel/widgets/clay_spin_wheel.dart';

void main() {
  setUp(() {
    SpinWheelRepository.setMockInitialValues({});
    SettingsRepository.setMockInitialValues({});
  });

  tearDown(() {
    SpinWheelRepository.setMockInitialValues();
    SettingsRepository.setMockInitialValues();
  });

  group('SpinWheelController Unit Tests', () {
    test('Starts on default party preset and can switch presets', () {
      final controller = SpinWheelController();
      expect(controller.source, SpinWheelSource.preset);
      expect(controller.selectedPresetId, 'party');
      expect(controller.activeItems.length, 8);
      expect(controller.canSpin, isTrue);

      controller.selectPreset('hangout');
      expect(controller.selectedPresetId, 'hangout');
      expect(controller.activeItems.length, 6);
      expect(controller.activeSourceTitle, SpinWheelStrings.presetHangoutTitle);
    });

    test('Validates custom items, persists, updates, and deletes', () async {
      final controller = SpinWheelController();

      expect(
        await controller.addCustomItem('   '),
        SpinWheelStrings.validationEmpty,
      );
      expect(
        await controller.addCustomItem('a' * 61),
        SpinWheelStrings.validationTooLong,
      );

      expect(await controller.addCustomItem('Push up 5 kali'), isNull);
      expect(controller.source, SpinWheelSource.custom);
      expect(controller.canSpin, isFalse); // needs min 2 items

      expect(
        await controller.addCustomItem('push up 5 kali'),
        SpinWheelStrings.validationDuplicate,
      );

      expect(await controller.addCustomItem('Nyanyi bareng'), isNull);
      expect(controller.canSpin, isTrue);
      expect(controller.customItems, hasLength(2));

      // Update item
      final firstId = controller.customItems.first.id;
      expect(await controller.updateCustomItem(firstId, 'Lompat 5 kali'), isNull);
      expect(controller.customItems.first.text, 'Lompat 5 kali');

      // Reload into a fresh controller to verify persistence
      final reloaded = SpinWheelController();
      await reloaded.load();
      expect(reloaded.customItems.map((e) => e.text).toList(), [
        'Lompat 5 kali',
        'Nyanyi bareng',
      ]);

      // Delete item
      await controller.removeCustomItem(firstId);
      expect(controller.customItems, hasLength(1));
      expect(controller.canSpin, isFalse);
    });

    test('Enforces max 12 custom items and supports copyPresetToCustom', () async {
      final controller = SpinWheelController();
      for (var i = 1; i <= 12; i++) {
        expect(await controller.addCustomItem('Tantangan $i'), isNull);
      }
      expect(
        await controller.addCustomItem('Tantangan 13'),
        SpinWheelStrings.validationMaxItems,
      );

      await controller.clearCustomItems();
      expect(controller.customItems, isEmpty);

      await controller.copyPresetToCustom('hangout');
      expect(controller.source, SpinWheelSource.custom);
      expect(controller.customItems, hasLength(6));
    });

    test('Angle math aligns targetIndex with sliceIndexAtAngle', () {
      final controller = SpinWheelController(random: math.Random(42));
      var currentAngle = 0.0;

      for (final count in [2, 3, 6, 8, 12]) {
        for (var i = 0; i < 15; i++) {
          final plan = controller.computeNextSpinTarget(
            currentAngle: currentAngle,
            itemCount: count,
          );
          expect(plan.targetAngle, greaterThan(currentAngle));
          expect(
            SpinWheelController.sliceIndexAtAngle(plan.targetAngle, count),
            equals(plan.targetIndex),
          );
          currentAngle = plan.targetAngle;
        }
      }
    });
  });

  group('SpinWheelScreen & Editor Widget Tests', () {
    testWidgets('Navigates from Home to SpinWheelScreen and spins with reduce motion', (
      tester,
    ) async {
      final settings = SettingsController()..setReduceMotion(true);
      final spinController = SpinWheelController(random: math.Random(7));

      await tester.pumpWidget(
        PlayItApp(
          settingsController: settings,
          spinWheelController: spinController,
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(AppStrings.spinWheel));
      await tester.tap(find.text(AppStrings.spinWheel));
      await tester.pumpAndSettle();

      expect(find.byType(SpinWheelScreen), findsOneWidget);
      expect(find.byType(ClaySpinWheel), findsOneWidget);
      expect(find.text(SpinWheelStrings.presetPartyTitle), findsOneWidget);

      // Tap Putar Roda -> reduce motion immediately displays result dialog
      await tester.tap(find.text(SpinWheelStrings.spinButtonLabel));
      await tester.pumpAndSettle();

      expect(find.text(SpinWheelStrings.resultDialogTitle), findsOneWidget);
      await tester.tap(find.text(SpinWheelStrings.closeButton));
      await tester.pumpAndSettle();

      expect(find.text(SpinWheelStrings.resultDialogTitle), findsNothing);
      expect(find.text(SpinWheelStrings.resultBadge), findsOneWidget);
    });

    testWidgets('User can switch preset and create custom challenges in editor', (
      tester,
    ) async {
      final spinController = SpinWheelController();

      await tester.pumpWidget(
        PlayItApp(
          spinWheelController: spinController,
          initialRoute: AppRoutes.spinwheel,
        ),
      );
      await tester.pumpAndSettle();

      // Open preset picker sheet and switch to Nongkrong & Makan
      await tester.tap(find.text(SpinWheelStrings.presetPartyTitle));
      await tester.pumpAndSettle();

      expect(find.text(SpinWheelStrings.presetSheetTitle), findsOneWidget);
      await tester.tap(find.text(SpinWheelStrings.presetHangoutTitle));
      await tester.pumpAndSettle();

      expect(find.text(SpinWheelStrings.presetHangoutTitle), findsOneWidget);

      // Open editor screen via top-right tune button
      await tester.tap(
        find.bySemanticsLabel(SpinWheelStrings.editWheelSemanticLabel),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SpinWheelEditorScreen), findsOneWidget);

      // Switch to Kustom tab and add 2 custom challenges
      await tester.tap(find.text(SpinWheelStrings.modeCustomTab));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Traktir kopi');
      await tester.tap(find.text(SpinWheelStrings.addChallengeButton));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Nyanyi dangdut');
      await tester.tap(find.text(SpinWheelStrings.addChallengeButton));
      await tester.pumpAndSettle();

      expect(find.text('Traktir kopi'), findsOneWidget);
      expect(find.text('Nyanyi dangdut'), findsOneWidget);

      // Apply custom wheel and return to SpinWheelScreen
      await tester.ensureVisible(
        find.text(SpinWheelStrings.useThisWheelButton),
      );
      await tester.tap(find.text(SpinWheelStrings.useThisWheelButton));
      await tester.pumpAndSettle();

      expect(find.byType(SpinWheelScreen), findsOneWidget);
      expect(find.text(SpinWheelStrings.customModeTitle), findsOneWidget);
      expect(spinController.activeItems, hasLength(2));
    });

    testWidgets('No overflow at 320x568 with 1.3x text scale on SpinWheelScreen', (
      tester,
    ) async {
      addTearDown(() {
        tester.view.reset();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      tester.view.physicalSize = const Size(320 * 2, 568 * 2);
      tester.view.devicePixelRatio = 2.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;

      await tester.pumpWidget(
        const PlayItApp(initialRoute: AppRoutes.spinwheel),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
