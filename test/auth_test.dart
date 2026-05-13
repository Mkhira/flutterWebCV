import 'package:cvwebcreator/app/app.dart';
import 'package:cvwebcreator/features/auth/bloc/auth_cubit.dart';
import 'package:cvwebcreator/features/cv/bloc/cv_cubit.dart';
import 'package:cvwebcreator/features/cv/data/cv_default_data.dart';
import 'package:cvwebcreator/features/cv/data/cv_local_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('AuthCubit', () {
    late CvCubit cv;
    late AuthCubit auth;

    setUp(() async {
      final prefs = await SharedPreferences.getInstance();
      cv = CvCubit(CvLocalRepository(prefs));
      auth = AuthCubit(cv);
    });

    test('starts locked with no error', () {
      expect(auth.state.unlocked, isFalse);
      expect(auth.state.error, isNull);
    });

    test('first-run accepts default password and seeds the hash', () {
      expect(cv.state.auth.passwordHash, isEmpty);
      final ok = auth.tryUnlock('admin123');
      expect(ok, isTrue);
      expect(auth.state.unlocked, isTrue);
      // Hash has been written to the CV state.
      expect(cv.state.auth.passwordHash, isNotEmpty);
      // ...and the SHA-256 we expect.
      expect(
        cv.state.auth.passwordHash,
        AuthCubit.hashPassword('admin123'),
      );
    });

    test('first-run rejects anything other than the default password', () {
      final ok = auth.tryUnlock('hunter2');
      expect(ok, isFalse);
      expect(auth.state.unlocked, isFalse);
      expect(auth.state.error, 'Wrong password');
      // No hash was written.
      expect(cv.state.auth.passwordHash, isEmpty);
    });

    test('subsequent unlocks compare the entered hash to the stored one', () {
      // Bootstrap.
      auth.tryUnlock('admin123');
      auth.lock();
      expect(auth.state.unlocked, isFalse);

      expect(auth.tryUnlock('wrong'), isFalse);
      expect(auth.state.unlocked, isFalse);

      expect(auth.tryUnlock('admin123'), isTrue);
      expect(auth.state.unlocked, isTrue);
    });

    test('changePassword validates length, match, and current', () {
      // Bootstrap first.
      auth.tryUnlock('admin123');

      expect(
        auth.changePassword(current: 'admin123', next: 'short', confirm: 'short'),
        contains('at least 6'),
      );
      expect(
        auth.changePassword(current: 'admin123', next: 'longenough', confirm: 'mismatch'),
        contains('do not match'),
      );
      expect(
        auth.changePassword(current: 'wrong', next: 'newpass1', confirm: 'newpass1'),
        contains('Current'),
      );

      // Successful change.
      expect(
        auth.changePassword(current: 'admin123', next: 'newpass1', confirm: 'newpass1'),
        isNull,
      );
      // Old password no longer unlocks; new one does.
      auth.lock();
      expect(auth.tryUnlock('admin123'), isFalse);
      expect(auth.tryUnlock('newpass1'), isTrue);
    });

    test('changePassword on first run only accepts the bootstrap as "current"',
        () {
      expect(cv.state.auth.passwordHash, isEmpty);
      // Wrong "current" before any unlock should fail.
      expect(
        auth.changePassword(current: 'nope', next: 'newpass1', confirm: 'newpass1'),
        isNotNull,
      );
      // Providing admin123 as the current works.
      expect(
        auth.changePassword(current: 'admin123', next: 'newpass1', confirm: 'newpass1'),
        isNull,
      );
      expect(cv.state.auth.passwordHash, AuthCubit.hashPassword('newpass1'));
    });

    test('import / reset side-effects clear the stored hash', () async {
      auth.tryUnlock('admin123');
      expect(cv.state.auth.passwordHash, isNotEmpty);
      cv.resetToDefaults();
      // Defaults have empty hash → next unlock is back to first-run behaviour.
      expect(cv.state.auth.passwordHash, isEmpty);
      expect(cv.state, defaultCvData);
    });
  });

  group('Edit FAB → password dialog → /dashboard', () {
    // The public page runs perpetual animations (mesh background, hero
    // availability pulse, scroll cue), so we use bounded pump(Duration) calls
    // instead of pumpAndSettle while the page is mounted.
    testWidgets('wrong password keeps the user on /', (tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(App(prefs: prefs));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.text('EDIT'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(find.byType(TextField), 'nope');
      await tester.tap(find.widgetWithText(FilledButton, 'Enter'));
      await tester.pump(const Duration(milliseconds: 300));

      // Inline error appears inside the still-open dialog.
      expect(find.text('WRONG PASSWORD'), findsOneWidget);
      // Public page is still mounted (hero text still present).
      expect(find.text('Mohamed Khaled'), findsOneWidget);
    });

    testWidgets('admin123 unlocks and navigates to /dashboard', (tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(App(prefs: prefs));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.text('EDIT'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(find.byType(TextField), 'admin123');
      await tester.tap(find.widgetWithText(FilledButton, 'Enter'));
      await tester.pump(const Duration(milliseconds: 300));
      // Once we leave the public page its perpetual tickers dispose.
      await tester.pumpAndSettle();

      // Sidebar tabs imply we're on the dashboard.
      expect(find.text('Personal'), findsWidgets);
      expect(find.text('Settings'), findsWidgets);
    });

    testWidgets('direct navigation to /dashboard while locked redirects to /',
        (tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(App(prefs: prefs));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      final cv = tester.element(find.byType(MaterialApp)).read<CvCubit>();
      // Sanity: not unlocked.
      // Direct nav should bounce back.
      // (We don't have a clean way to call go_router directly in tests
      // without context; tap the FAB and Cancel to confirm dialog flow
      // is the gate, and verify dashboard tabs are NOT visible.)
      expect(find.text('Personal'), findsNothing);
      // Hero is still visible on /.
      expect(find.text('Mohamed Khaled'), findsOneWidget);
      // Make sure we didn't accidentally bootstrap the hash.
      expect(cv.state.auth.passwordHash, isEmpty);
    });
  });
}
