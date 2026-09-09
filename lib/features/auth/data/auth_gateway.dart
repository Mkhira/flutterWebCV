import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Identity provider behind the editor gate. The cubit only ever sees
/// "signed in or not" plus user-facing error strings, so the UI is the same
/// whether the backend is Firebase Auth or the local dev fallback.
abstract class AuthGateway {
  /// Whether a session already exists (e.g. restored after a reload).
  bool get isSignedIn;

  /// Emits whenever the session appears or disappears.
  Stream<bool> get signedInChanges;

  /// Whether the sign-in form needs an email address (Firebase) or just a
  /// password (local fallback).
  bool get requiresEmail;

  /// Hint shown under the sign-in form, if the gateway has a well-known
  /// bootstrap credential. `null` for real backends.
  String? get bootstrapHint;

  /// Returns `null` on success, otherwise a message for the user.
  Future<String?> signIn({required String email, required String password});

  Future<void> signOut();

  /// Returns `null` on success, otherwise a message for the user.
  Future<String?> changePassword({
    required String current,
    required String next,
  });
}

/// Device-local gate used by tests and non-Firebase runs. Mirrors the
/// original HTML app: a SHA-256 hash in local storage, bootstrapped by
/// `admin123` on first use. This is a convenience gate, **not** security.
class LocalAuthGateway implements AuthGateway {
  LocalAuthGateway(this._prefs);

  static const defaultPassword = 'admin123';
  static const storageKey = 'cv_editor_password_hash';

  final SharedPreferences _prefs;
  bool _signedIn = false;

  static String hashPassword(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  String get _storedHash => _prefs.getString(storageKey) ?? '';

  @override
  bool get isSignedIn => _signedIn;

  @override
  Stream<bool> get signedInChanges => const Stream.empty();

  @override
  bool get requiresEmail => false;

  @override
  String? get bootstrapHint => 'Default: $defaultPassword';

  @override
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final stored = _storedHash;
    if (stored.isEmpty) {
      if (password != defaultPassword) return 'Wrong password';
      await _prefs.setString(storageKey, hashPassword(password));
      _signedIn = true;
      return null;
    }
    if (hashPassword(password) != stored) return 'Wrong password';
    _signedIn = true;
    return null;
  }

  @override
  Future<void> signOut() async {
    _signedIn = false;
  }

  @override
  Future<String?> changePassword({
    required String current,
    required String next,
  }) async {
    final stored = _storedHash;
    final currentOk =
        stored.isEmpty ? current == defaultPassword : hashPassword(current) == stored;
    if (!currentOk) return 'Current password is incorrect.';
    await _prefs.setString(storageKey, hashPassword(next));
    return null;
  }
}
