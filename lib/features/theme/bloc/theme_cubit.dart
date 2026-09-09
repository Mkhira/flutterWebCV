import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the user's theme choice using the same storage key the HTML
/// version uses (`cv_theme` with values `"dark"` | `"light"`), so an existing
/// browser visitor keeps their preference when migrating to the Flutter app.
///
/// First-time visitors land on the light theme; dark is an explicit opt-in
/// via the nav toggle and is remembered across sessions.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._prefs) : super(_readInitial(_prefs));

  static const _storageKey = 'cv_theme';

  final SharedPreferences _prefs;

  static ThemeMode _readInitial(SharedPreferences prefs) {
    final raw = prefs.getString(_storageKey);
    if (raw == 'dark') return ThemeMode.dark;
    return ThemeMode.light;
  }

  /// Flip between dark and light (we never expose `system` mode — the HTML
  /// version only has two themes).
  Future<void> toggle() async {
    final next = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await _persist(next);
    emit(next);
  }

  Future<void> setTheme(ThemeMode mode) async {
    if (mode == state) return;
    await _persist(mode);
    emit(mode);
  }

  Future<void> _persist(ThemeMode mode) async {
    await _prefs.setString(
      _storageKey,
      mode == ThemeMode.light ? 'light' : 'dark',
    );
  }
}
