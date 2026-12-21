// Tests for the hold-key navigation (1, 2, 3) on the lock screen.
// Run with: flutter test
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dvault/main.dart';
import 'package:dvault/state/app_controller.dart';

/// Presses a keypad digit, keeps it down for [ms] milliseconds, then lifts it.
Future<void> holdDigit(WidgetTester tester, int digit, int ms) async {
  final g = await tester.startGesture(tester.getCenter(find.text('$digit')));
  await tester.pump(Duration(milliseconds: ms));
  await g.up();
  await tester.pumpAndSettle();
}

/// Starts the app on the lock screen (setup already done) with the default keys.
Future<void> openLockScreen(WidgetTester tester) async {
  final app = AppController.I;
  app.onboarded = true;
  app.setHoldKey(HoldAction.newVault, 1);
  app.setHoldKey(HoldAction.settings, 2);
  app.setHoldKey(HoldAction.recovery, 3);
  app.setHoldMs(1500);
  await tester.pumpWidget(const DVaultApp());
  await tester.pumpAndSettle();
  expect(find.text('Enter your PIN'), findsOneWidget);
}

void main() {
  group('Shortcut assignment', () {
    test('TC-01 default keys are 1 new vault, 2 settings, 3 recovery', () {
      final app = AppController.I;
      app.setHoldKey(HoldAction.newVault, 1);
      app.setHoldKey(HoldAction.settings, 2);
      app.setHoldKey(HoldAction.recovery, 3);
      expect(app.actionForDigit(1), HoldAction.newVault);
      expect(app.actionForDigit(2), HoldAction.settings);
      expect(app.actionForDigit(3), HoldAction.recovery);
      expect(app.actionForDigit(5), isNull);
    });

    test('TC-02 picking a number already in use swaps the two shortcuts', () {
      final app = AppController.I;
      app.setHoldKey(HoldAction.newVault, 1);
      app.setHoldKey(HoldAction.settings, 2);
      app.setHoldKey(HoldAction.settings, 1);
      expect(app.holdKey(HoldAction.settings), 1);
      expect(app.holdKey(HoldAction.newVault), 2);
      app.setHoldKey(HoldAction.newVault, 1); // restore
    });
  });

  group('Lock screen navigation', () {
    testWidgets('TC-03 holding 1 opens the New vault screen', (tester) async {
      await openLockScreen(tester);
      await holdDigit(tester, 1, 1600);
      expect(find.text('New vault'), findsOneWidget);
    });

    testWidgets('TC-04 holding 2 opens Settings', (tester) async {
      await openLockScreen(tester);
      await holdDigit(tester, 2, 1600);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('DURESS & WIPE'), findsOneWidget);
    });

    testWidgets('TC-05 holding 3 starts recovery (coming-soon message)', (tester) async {
      await openLockScreen(tester);
      await holdDigit(tester, 3, 1600);
      expect(find.text('Recovery images: coming soon'), findsOneWidget);
    });

    testWidgets('TC-06 a short tap types the digit and does not navigate', (tester) async {
      await openLockScreen(tester);
      await holdDigit(tester, 1, 100);
      expect(find.text('Enter your PIN'), findsOneWidget);
      expect(find.text('New vault'), findsNothing);
    });

    testWidgets('TC-07 holding a number with no shortcut does nothing', (tester) async {
      await openLockScreen(tester);
      await holdDigit(tester, 5, 1600);
      expect(find.text('Enter your PIN'), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
    });

    testWidgets('TC-08 releasing before the hold time does not navigate', (tester) async {
      await openLockScreen(tester);
      await holdDigit(tester, 2, 1200);
      expect(find.text('Settings'), findsNothing);
    });

    testWidgets('TC-09 changed keys are used on the lock screen', (tester) async {
      await openLockScreen(tester);
      AppController.I.setHoldKey(HoldAction.settings, 7);
      await tester.pump();
      await holdDigit(tester, 7, 1600);
      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets('TC-10 Back from Settings returns to the lock screen', (tester) async {
      await openLockScreen(tester);
      await holdDigit(tester, 2, 1600);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Enter your PIN'), findsOneWidget);
    });
  });
}
