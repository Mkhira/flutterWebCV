import 'package:cvwebcreator/app/app.dart';
import 'package:cvwebcreator/features/theme/bloc/theme_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App boots and renders the public CV page', (tester) async {
    // Desktop-sized test surface so all responsive branches lay out cleanly.
    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(App(prefs: prefs));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    // Hero copy (visible at the initial scroll offset of 0).
    expect(find.text('AVAILABLE · 2026'), findsOneWidget);
    expect(find.text('Mohamed Khaled'), findsOneWidget);
    expect(find.text('Khira'), findsOneWidget);

    // The page is now a CustomScrollView so off-screen sections are lazy.
    // Drag through each section in turn and assert their key text appears.
    final scrollable = find.byType(Scrollable).first;

    Future<void> dragUntil(String label, {int maxDrags = 12}) async {
      for (var i = 0; i < maxDrags; i++) {
        if (find.text(label).evaluate().isNotEmpty) return;
        await tester.drag(scrollable, const Offset(0, -600));
        await tester.pump(const Duration(milliseconds: 80));
      }
    }

    await dragUntil('Senior Mobile Developer (Flutter / MAUI / React Native)');
    expect(
      find.text('Senior Mobile Developer (Flutter / MAUI / React Native)'),
      findsWidgets,
    );
    await dragUntil('Mobile Development'); // skills category
    expect(find.text('Mobile Development'), findsWidgets);
    await dragUntil('ZAKATY'); // project
    expect(find.text('ZAKATY'), findsWidgets);
    await dragUntil('Arabic'); // language
    expect(find.text('Arabic'), findsWidgets);
    // Footer carries copyright + location after the clarify pass dropped the
    // self-referential "Set in Inter Tight & Instrument Serif" credit.
    await dragUntil('© 2026 Mohamed Khaled Khira');
    expect(find.text('© 2026 Mohamed Khaled Khira'), findsWidgets);
  });

  testWidgets('Theme toggle in the nav flips the persisted value',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(App(prefs: prefs));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    expect(prefs.getString('cv_theme'), isNull);

    // Tooltip is now state-aware: on dark default it advertises the next action.
    await tester.tap(find.byTooltip('Switch to light theme'));
    await tester.pump();
    expect(prefs.getString('cv_theme'), 'light');
  });

  test('ThemeCubit loads stored theme on construction', () async {
    SharedPreferences.setMockInitialValues({'cv_theme': 'light'});
    final prefs = await SharedPreferences.getInstance();
    final cubit = ThemeCubit(prefs);
    expect(cubit.state, ThemeMode.light);
  });

  test('ThemeCubit toggle persists "light" then "dark" round-trip', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = ThemeCubit(prefs);

    expect(cubit.state, ThemeMode.dark);
    await cubit.toggle();
    expect(cubit.state, ThemeMode.light);
    expect(prefs.getString('cv_theme'), 'light');
    await cubit.toggle();
    expect(cubit.state, ThemeMode.dark);
    expect(prefs.getString('cv_theme'), 'dark');
  });
}
