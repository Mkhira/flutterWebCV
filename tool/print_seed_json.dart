// Prints the seeded CV as JSON (pretty printed). Used to seed the Firestore
// `site/cv` document from the same Dart data the app ships with:
//
//   dart run tool/print_seed_json.dart > seed.json
import 'dart:convert';

import 'package:cvwebcreator/features/cv/data/cv_default_data.dart';

void main() {
  const encoder = JsonEncoder.withIndent('  ');
  // ignore: avoid_print
  print(encoder.convert(defaultCvData.toJson()));
}
