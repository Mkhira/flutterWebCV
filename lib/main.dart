import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/boot.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();
  final prefs = await SharedPreferences.getInstance();
  runApp(App(prefs: prefs));
  // First frame is on screen → drop the HTML boot splash (web only).
  WidgetsBinding.instance.addPostFrameCallback((_) => dismissSplash());
}
