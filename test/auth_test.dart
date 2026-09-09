import 'dart:async';

import 'package:cvwebcreator/app/app.dart';
import 'package:cvwebcreator/features/auth/bloc/auth_cubit.dart';
import 'package:cvwebcreator/features/auth/data/auth_gateway.dart';
import 'package:cvwebcreator/features/cv/bloc/cv_cubit.dart';
import 'package:cvwebcreator/features/cv/data/cv_local_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('AuthCubit with LocalAuthGateway', () {
    late SharedPreferences prefs;
    late AuthCubit auth;

    setUp(() async {
      prefs = await SharedPreferences.getInstance();
      auth = AuthCubit(LocalAuthGateway(prefs));
    });

    test('starts locked with no error', () {
      expect(auth.state.unlocked, isFalse);
      expect(auth.state.error, isNull);
      expect(auth.requiresEmail, isFalse);
      expect(auth.bootstrapHint, contains('admin123'));
    });

    test('first-run accepts default password and seeds the hash', () async {
      expect(prefs.getString(LocalAuthGateway.storageKey), isNull);
      final ok = await auth.tryUnlock(password: 'admin123');
      expect(ok, isTrue);
      expect(auth.state.unlocked, isTrue);
      expect(
        prefs.getString(LocalAuthGateway.storageKey),
        LocalAuthGateway.hashPassword('admin123'),
      );
    });

    test('first-run rejects anything other than the default password',
        () async {
      final ok = await auth.tryUnlock(password: 'hunter2');
      expect(ok, isFalse);
      expect(auth.state.unlocked, isFalse);
      expect(auth.state.error, 'Wrong password');
      expect(prefs.getString(LocalAuthGateway.storageKey), isNull);
    });

    test('subsequent unlocks compare the entered hash to the stored one',
        () async {
      await auth.tryUnlock(password: 'admin123');
      await auth.lock();
      expect(auth.state.unlocked, isFalse);

      expect(await auth.tryUnlock(password: 'wrong'), isFalse);
      expect(auth.state.unlocked, isFalse);

      expect(await auth.tryUnlock(password: 'admin123'), isTrue);
      expect(auth.state.unlocked, isTrue);
    });

    test('changePassword validates length, match, and current', () async {
      await auth.tryUnlock(password: 'admin123');

      expect(
        await auth.changePassword(
            current: 'admin123', next: 'short', confirm: 'short'),
        contains('at least 6'),
      );
      expect(
        await auth.changePassword(
            current: 'admin123', next: 'longenough', confirm: 'mismatch'),
        contains('do not match'),
      );
      expect(
        await auth.changePassword(
            current: 'wrong', next: 'newpass1', confirm: 'newpass1'),
        contains('Current'),
      );

      expect(
        await auth.changePassword(
            current: 'admin123', next: 'newpass1', confirm: 'newpass1'),
        isNull,
      );
      await auth.lock();
      expect(await auth.tryUnlock(password: 'admin123'), isFalse);
      expect(await auth.tryUnlock(password: 'newpass1'), isTrue);
    });

    test('changePassword on first run only accepts the bootstrap as "current"',
        () async {
      expect(
        await auth.changePassword(
            current: 'nope', next: 'newpass1', confirm: 'newpass1'),
        isNotNull,
      );
      expect(
        await auth.changePassword(
            current: 'admin123', next: 'newpass1', confirm: 'newpass1'),
        isNull,
      );
      expect(
        prefs.getString(LocalAuthGateway.storageKey),
        LocalAuthGateway.hashPassword('newpass1'),
      );
    });

    test('the CV data no longer carries a password hash', () async {
      final cv = CvCubit(CvLocalRepository(prefs));
      await auth.tryUnlock(password: 'admin123');
      expect(cv.state.toJson().containsKey('auth'), isFalse);
    });
  });

  group('AuthCubit with a pre-existing session', () {
    test('starts unlocked when the gateway already has a session', () {
      final auth = AuthCubit(_FakeGateway(signedIn: true));
      expect(auth.state.unlocked, isTrue);
    });

    test('reflects sessions ended elsewhere', () async {
      final gateway = _FakeGateway(signedIn: true);
      final auth = AuthCubit(gateway);
      gateway.emit(false);
      await Future<void>.delayed(Duration.zero);
      expect(auth.state.unlocked, isFalse);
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
      expect(find.text('Mohamed'), findsOneWidget);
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

    testWidgets('an email-based gateway shows the email field pre-filled',
        (tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        App(prefs: prefs, authGateway: _FakeGateway(requiresEmail: true)),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.text('EDIT'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('login-email')), findsOneWidget);
      expect(find.text('khaledkhaira@gmail.com'), findsOneWidget);
      expect(find.text('admin123'), findsNothing);
    });

    testWidgets('a restored session skips the dialog', (tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        App(prefs: prefs, authGateway: _FakeGateway(signedIn: true)),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.text('EDIT'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsWidgets);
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

      final auth = tester.element(find.byType(MaterialApp)).read<AuthCubit>();
      expect(auth.state.unlocked, isFalse);
      expect(find.text('Personal'), findsNothing);
      expect(find.text('Mohamed'), findsOneWidget);
      expect(prefs.getString(LocalAuthGateway.storageKey), isNull);
    });
  });
}

class _FakeGateway implements AuthGateway {
  _FakeGateway({bool signedIn = false, this.requiresEmail = false})
      : _signedIn = signedIn;

  bool _signedIn;
  final _changes = StreamController<bool>.broadcast();

  void emit(bool signedIn) {
    _signedIn = signedIn;
    _changes.add(signedIn);
  }

  @override
  bool get isSignedIn => _signedIn;

  @override
  Stream<bool> get signedInChanges => _changes.stream;

  @override
  final bool requiresEmail;

  @override
  String? get bootstrapHint => null;

  @override
  Future<String?> signIn({required String email, required String password}) async {
    if (password == 'secret') {
      _signedIn = true;
      return null;
    }
    return 'Wrong email or password';
  }

  @override
  Future<void> signOut() async => _signedIn = false;

  @override
  Future<String?> changePassword({
    required String current,
    required String next,
  }) async =>
      null;
}
