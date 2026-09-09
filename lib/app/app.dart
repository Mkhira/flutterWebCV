import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/auth/bloc/auth_cubit.dart';
import '../features/auth/data/auth_gateway.dart';
import '../features/cv/bloc/cv_cubit.dart';
import '../features/cv/data/cv_local_repository.dart';
import '../features/cv/data/cv_repository.dart';
import '../features/theme/bloc/theme_cubit.dart';
import 'router.dart';
import 'theme.dart';

/// Root widget. Production (`main.dart`) injects the Firebase-backed
/// repository and auth gateway; tests and offline runs fall back to the
/// device-local implementations when those are omitted.
class App extends StatefulWidget {
  const App({
    super.key,
    required this.prefs,
    this.cvRepository,
    this.authGateway,
  });

  final SharedPreferences prefs;
  final CvRepository? cvRepository;
  final AuthGateway? authGateway;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final _cvRepo =
      widget.cvRepository ?? CvLocalRepository(widget.prefs);
  late final _cvCubit = CvCubit(_cvRepo);
  late final _authCubit =
      AuthCubit(widget.authGateway ?? LocalAuthGateway(widget.prefs));
  late final _themeCubit = ThemeCubit(widget.prefs);
  late final _router = buildRouter(_authCubit);

  @override
  void dispose() {
    _router.dispose();
    _cvCubit.close();
    _authCubit.close();
    _themeCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _themeCubit),
        BlocProvider.value(value: _cvCubit),
        BlocProvider.value(value: _authCubit),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            // Browser tab title follows the published name and headline.
            onGenerateTitle: (context) {
              final p = context.watch<CvCubit>().state.personal;
              final parts = [p.fullName, p.title]
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty);
              return parts.isEmpty ? 'CV' : parts.join(' — ');
            },
            debugShowCheckedModeBanner: false,
            theme: CvThemes.light(),
            darkTheme: CvThemes.dark(),
            themeMode: themeMode,
            // Cross-fade colours when the visitor flips the theme toggle.
            themeAnimationDuration: const Duration(milliseconds: 350),
            themeAnimationCurve: Curves.easeOutCubic,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
