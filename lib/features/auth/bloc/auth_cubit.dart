import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cv/bloc/cv_cubit.dart';
import 'auth_state.dart';

/// Client-side editor gate. Matches the HTML version's behaviour
/// (cvWeb.html line 2575+):
/// - Password is stored as a SHA-256 hash in `CvData.auth.passwordHash`.
/// - On first run that hash is empty and the default password `admin123`
///   bootstraps it.
/// - This is a convenience gate, **not** real security — anyone with the
///   exported JSON can read the hash. Real auth needs a backend.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._cv) : super(const AuthState());

  static const defaultPassword = 'admin123';
  static const minPasswordLength = 6;

  final CvCubit _cv;

  static String hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  /// Try to unlock the editor with [password].
  ///
  /// Returns `true` on success. On first run (no hash stored yet) accepting
  /// [defaultPassword] also seeds the stored hash so subsequent unlocks
  /// require the matching hash.
  bool tryUnlock(String password) {
    final stored = _cv.state.auth.passwordHash;
    final entered = hashPassword(password);

    if (stored.isEmpty) {
      if (password == defaultPassword) {
        _cv.updatePasswordHash(entered);
        emit(const AuthState(unlocked: true));
        return true;
      }
      emit(const AuthState(error: 'Wrong password'));
      return false;
    }

    if (entered == stored) {
      emit(const AuthState(unlocked: true));
      return true;
    }
    emit(const AuthState(error: 'Wrong password'));
    return false;
  }

  /// Lock the editor again — usually called when leaving /dashboard.
  void lock() => emit(const AuthState());

  void clearError() {
    if (state.error == null) return;
    emit(state.copyWith(clearError: true));
  }

  /// Change the stored password.
  ///
  /// Returns `null` on success; otherwise a user-facing message describing
  /// what failed.
  String? changePassword({
    required String current,
    required String next,
    required String confirm,
  }) {
    if (next.length < minPasswordLength) {
      return 'New password must be at least $minPasswordLength characters.';
    }
    if (next != confirm) {
      return 'New password and confirmation do not match.';
    }
    final stored = _cv.state.auth.passwordHash;
    if (stored.isEmpty) {
      // First-time setup: only allow when current matches the bootstrap.
      if (current != defaultPassword) {
        return 'Current password is incorrect.';
      }
    } else if (hashPassword(current) != stored) {
      return 'Current password is incorrect.';
    }
    _cv.updatePasswordHash(hashPassword(next));
    return null;
  }
}
