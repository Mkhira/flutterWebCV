import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_gateway.dart';
import 'auth_state.dart';

/// Editor gate. Delegates identity to an [AuthGateway] (Firebase Auth in
/// production, a local hash in tests) and exposes a single `unlocked` flag
/// the router and the Edit button key off.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._gateway)
      : super(AuthState(unlocked: _gateway.isSignedIn)) {
    // Sessions restored by Firebase (page reload) or ended elsewhere
    // (another tab signing out) must be reflected without user action.
    _subscription = _gateway.signedInChanges.listen((signedIn) {
      if (signedIn != state.unlocked) {
        emit(AuthState(unlocked: signedIn));
      }
    });
  }

  static const minPasswordLength = 6;

  final AuthGateway _gateway;
  StreamSubscription<bool>? _subscription;

  bool get requiresEmail => _gateway.requiresEmail;
  String? get bootstrapHint => _gateway.bootstrapHint;

  /// Try to unlock the editor. Returns `true` on success; on failure the
  /// state carries a user-facing [AuthState.error].
  Future<bool> tryUnlock({String email = '', required String password}) async {
    emit(state.copyWith(busy: true, clearError: true));
    final error = await _gateway.signIn(email: email.trim(), password: password);
    if (error == null) {
      emit(const AuthState(unlocked: true));
      return true;
    }
    emit(AuthState(error: error));
    return false;
  }

  /// Lock the editor and end the session.
  Future<void> lock() async {
    await _gateway.signOut();
    emit(const AuthState());
  }

  void clearError() {
    if (state.error == null) return;
    emit(state.copyWith(clearError: true));
  }

  /// Change the password. Returns `null` on success; otherwise a
  /// user-facing message describing what failed.
  Future<String?> changePassword({
    required String current,
    required String next,
    required String confirm,
  }) async {
    if (next.length < minPasswordLength) {
      return 'New password must be at least $minPasswordLength characters.';
    }
    if (next != confirm) {
      return 'New password and confirmation do not match.';
    }
    emit(state.copyWith(busy: true));
    try {
      return await _gateway.changePassword(current: current, next: next);
    } finally {
      emit(state.copyWith(busy: false));
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
