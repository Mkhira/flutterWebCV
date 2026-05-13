import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Mobile / desktop delivery: write [bytes] to a temp file under the system
/// cache directory, then surface it through the OS share sheet so the user
/// can save it to Files, mail it, etc.
Future<bool> deliverDocx({
  required Uint8List bytes,
  required String filename,
}) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$filename');
  await file.writeAsBytes(bytes, flush: true);
  final result = await Share.shareXFiles(
    [
      XFile(
        file.path,
        mimeType:
            'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
        name: filename,
      ),
    ],
    fileNameOverrides: [filename],
  );
  return result.status == ShareResultStatus.success;
}
