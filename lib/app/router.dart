import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/bloc/auth_cubit.dart';
import '../features/auth/bloc/auth_state.dart';
import '../features/cv/presentation/dashboard/dashboard_page.dart';
import '../features/cv/presentation/public/public_cv_page.dart';

GoRouter buildRouter(AuthCubit auth) {
  return GoRouter(
    initialLocation: '/',
    // Re-run redirects when the session changes so signing out (or a
    // session expiring) while on /dashboard bounces back to the site.
    refreshListenable: _CubitListenable(auth),
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const PublicCvPage(),
      ),
      GoRoute(
        path: '/dashboard',
        redirect: (context, state) {
          // Bounce back to the public page if the editor isn't unlocked —
          // the Edit FAB on / surfaces the sign-in dialog.
          return auth.state.unlocked ? null : '/';
        },
        builder: (context, state) => const DashboardPage(),
      ),
    ],
  );
}

/// Adapts the auth cubit's stream to the [Listenable] go_router expects.
/// Only `unlocked` transitions notify, so typing a wrong password does not
/// churn the router.
class _CubitListenable extends ChangeNotifier {
  _CubitListenable(AuthCubit cubit) {
    _unlocked = cubit.state.unlocked;
    _subscription = cubit.stream.listen((AuthState s) {
      if (s.unlocked == _unlocked) return;
      _unlocked = s.unlocked;
      notifyListeners();
    });
  }

  late bool _unlocked;
  late final StreamSubscription<AuthState> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
