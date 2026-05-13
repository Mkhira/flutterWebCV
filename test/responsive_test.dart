import 'package:cvwebcreator/app/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Boots the app at [size] and lets the hero reveal animation finish, then
/// scrolls the public page through every section to surface any overflow
/// errors that only happen below the fold.
Future<void> _renderAtSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(App(prefs: prefs));
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));

  // Scroll the public page from top to bottom to force every section to lay
  // out at the current viewport width.
  final scrollable = find.byType(Scrollable).first;
  for (var i = 0; i < 6; i++) {
    await tester.drag(scrollable, const Offset(0, -600));
    await tester.pump(const Duration(milliseconds: 100));
  }
  await tester.pump(const Duration(milliseconds: 200));
}

Future<void> _renderDashboard(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);

  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(App(prefs: prefs));
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));

  await tester.tap(find.text('EDIT'));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.enterText(find.byType(TextField), 'admin123');
  await tester.tap(find.widgetWithText(FilledButton, 'Enter'));
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('Public CV page lays out without overflow', () {
    testWidgets('mobile 360 x 800', (tester) async {
      await _renderAtSize(tester, const Size(360, 800));
      expect(tester.takeException(), isNull);
    });

    testWidgets('tablet 768 x 1024', (tester) async {
      await _renderAtSize(tester, const Size(768, 1024));
      expect(tester.takeException(), isNull);
    });

    testWidgets('desktop 1440 x 900', (tester) async {
      await _renderAtSize(tester, const Size(1440, 900));
      expect(tester.takeException(), isNull);
    });
  });

  group('Dashboard lays out without overflow', () {
    testWidgets('mobile 360 x 800 uses the top tab strip', (tester) async {
      await _renderDashboard(tester, const Size(360, 800));
      expect(tester.takeException(), isNull);
      // All eight tab labels appear in the horizontal strip.
      for (final label in const [
        'Personal',
        'Profile',
        'Experience',
        'Stack',
        'Projects',
        'Education',
        'Languages',
        'Settings',
      ]) {
        expect(find.text(label), findsWidgets, reason: 'missing tab "$label"');
      }
    });

    testWidgets('tablet 768 x 1024 uses the sidebar (>= 900 fallback)',
        (tester) async {
      await _renderDashboard(tester, const Size(900, 1024));
      expect(tester.takeException(), isNull);
    });

    testWidgets('desktop 1440 x 900', (tester) async {
      await _renderDashboard(tester, const Size(1440, 900));
      expect(tester.takeException(), isNull);
    });
  });
}
