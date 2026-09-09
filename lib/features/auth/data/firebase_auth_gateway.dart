import 'package:firebase_auth/firebase_auth.dart';

import 'auth_gateway.dart';

/// Production gate: Firebase Authentication with the Email/Password
/// provider. Only the owner's account exists in the project, and Firestore
/// rules key writes to that account's uid, so signing in here is what
/// actually authorises publishing.
class FirebaseAuthGateway implements AuthGateway {
  FirebaseAuthGateway(this._auth);

  final FirebaseAuth _auth;

  @override
  bool get isSignedIn => _auth.currentUser != null;

  @override
  Stream<bool> get signedInChanges =>
      _auth.authStateChanges().map((user) => user != null);

  @override
  bool get requiresEmail => true;

  @override
  String? get bootstrapHint => null;

  @override
  Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    if (email.isEmpty || password.isEmpty) {
      return 'Enter your email and password.';
    }
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _describe(e);
    } catch (_) {
      return 'Sign-in failed. Try again.';
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<String?> changePassword({
    required String current,
    required String next,
  }) async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) return 'You are not signed in.';
    try {
      // Firebase requires a recent sign-in before a password change; proving
      // the current password satisfies that and validates it in one step.
      final credential =
          EmailAuthProvider.credential(email: email, password: current);
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(next);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'invalid-credential' || e.code == 'wrong-password') {
        return 'Current password is incorrect.';
      }
      return _describe(e);
    } catch (_) {
      return 'Could not update the password. Try again.';
    }
  }

  static String _describe(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
      case 'invalid-email':
        return 'Wrong email or password';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      case 'weak-password':
        return 'That password is too weak.';
      case 'requires-recent-login':
        return 'Please sign in again before changing the password.';
      default:
        return e.message ?? 'Authentication failed (${e.code}).';
    }
  }
}
