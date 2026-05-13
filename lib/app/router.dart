import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/bloc/auth_cubit.dart';
import '../features/cv/presentation/dashboard/dashboard_page.dart';
import '../features/cv/presentation/public/public_cv_page.dart';

GoRouter buildRouter() {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const PublicCvPage(),
      ),
      GoRoute(
        path: '/dashboard',
        redirect: (context, state) {
          // Bounce back to the public page if the editor isn't unlocked —
          // the Edit FAB on / surfaces the password dialog.
          final unlocked = context.read<AuthCubit>().state.unlocked;
          return unlocked ? null : '/';
        },
        builder: (context, state) => const DashboardPage(),
      ),
    ],
  );
}
