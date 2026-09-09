import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/boot.dart';
import 'features/auth/data/firebase_auth_gateway.dart';
import 'features/cv/data/cv_firestore_repository.dart';
import 'features/cv/data/cv_local_repository.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  final prefs = await SharedPreferences.getInstance();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final auth = FirebaseAuth.instance;
  final repo = CvFirestoreRepository(
    firestore: FirebaseFirestore.instance,
    cache: CvLocalRepository(prefs),
    canPublish: () => auth.currentUser != null,
  );

  // Pull the published CV and the restored session before first paint so a
  // visitor never sees stale seed data and the owner never sees a locked
  // editor that unlocks a second later. Both are bounded: a slow network
  // falls back to the cached copy instead of holding the splash.
  await Future.wait([
    _bounded(repo.hydrate(), const Duration(seconds: 5)),
    _bounded(auth.authStateChanges().first, const Duration(seconds: 3)),
  ]);

  runApp(App(
    prefs: prefs,
    cvRepository: repo,
    authGateway: FirebaseAuthGateway(auth),
  ));
  // First frame is on screen → drop the HTML boot splash (web only).
  WidgetsBinding.instance.addPostFrameCallback((_) => dismissSplash());
}

Future<void> _bounded(Future<Object?> future, Duration timeout) async {
  try {
    await future.timeout(timeout);
  } catch (e) {
    debugPrint('Boot step skipped: $e');
  }
}
