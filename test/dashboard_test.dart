import 'package:cvwebcreator/app/app.dart';
import 'package:cvwebcreator/features/cv/bloc/cv_cubit.dart';
import 'package:cvwebcreator/features/cv/data/cv_local_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> bootAndNavigateToDashboard(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(App(prefs: prefs));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    // The Edit FAB now opens a password dialog — unlock with the bootstrap
    // password to land on /dashboard. The public page runs perpetual mesh /
    // hero / scroll-cue tickers, so pumpAndSettle while it's mounted would
    // never return; use bounded pumps until we navigate to /dashboard.
    await tester.tap(find.text('EDIT'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField), 'admin123');
    await tester.tap(find.widgetWithText(FilledButton, 'Enter'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  testWidgets('Dashboard renders sidebar with all 8 tabs', (tester) async {
    await bootAndNavigateToDashboard(tester);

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
      expect(find.text(label), findsWidgets, reason: 'tab "$label" missing');
    }
  });

  testWidgets('Editing the full name updates the underlying CvCubit',
      (tester) async {
    await bootAndNavigateToDashboard(tester);

    final fullNameField = find.widgetWithText(TextField, 'Mohamed Khaled Khira');
    expect(fullNameField, findsOneWidget);
    await tester.enterText(fullNameField, 'Alex Doe');
    await tester.pumpAndSettle();

    final cubit = tester.element(find.byType(MaterialApp)).read<CvCubit>();
    expect(cubit.state.personal.fullName, 'Alex Doe');
  });

  testWidgets('Reset to defaults restores seed data after edits',
      (tester) async {
    await bootAndNavigateToDashboard(tester);

    // Go to settings tab.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    // Make a change first.
    final cubit = tester.element(find.byType(MaterialApp)).read<CvCubit>();
    cubit.updateSummary('garbage');
    await tester.pumpAndSettle();
    expect(cubit.state.summary, 'garbage');

    await tester.tap(find.text('Reset to defaults'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Reset'));
    await tester.pumpAndSettle();

    expect(cubit.state.summary.startsWith('Senior Flutter Developer'), isTrue);
  });

  test('CvCubit persists edits to SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cubit = CvCubit(CvLocalRepository(prefs));
    cubit.updateSummary('persisted');
    // Wait for the fire-and-forget save.
    await Future<void>.delayed(Duration.zero);
    expect(prefs.getString('cv_data_v7'), contains('persisted'));
  });
}
